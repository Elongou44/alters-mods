#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
The Alters 探索雷达叠加层（单进程版）
登录后常驻，不显示窗口；检测到 radar.txt 有新鲜数据（游戏内）才浮现，游戏退出后自动隐藏。

用法：
    python radar.py            正常启动（常驻，按需显隐）
    python radar.py --selftest 只跑数据解析，不开窗口
    python radar.py --show     强制显示窗口（调试用）

关闭：
    点 ×         本次游戏内不再显示（游戏退出后自动复位）
    Shift + 点 ×  彻底退出进程
"""

import json
import math
import os
import sys
import time
import tkinter as tk

def _app_dir():
    # PyInstaller 打包后 __file__ 指向临时目录，必须用 exe 所在目录
    if getattr(sys, "frozen", False):
        return os.path.dirname(os.path.abspath(sys.executable))
    return os.path.dirname(os.path.abspath(__file__))

# The Lua exporter passes the exact radar.txt path as argv[1].
# Fall back to the exe folder for manual launches.
if len(sys.argv) > 1 and sys.argv[1]:
    RADAR_PATH = os.path.abspath(sys.argv[1])
else:
    RADAR_PATH = os.path.join(_app_dir(), "radar.txt")
TRAIL_PATH = os.path.join(_app_dir(), "trail.json")
LOCK_PATH = os.path.join(_app_dir(), "instance.lock")

WIN_SIZE = 300
RANGE_UNITS = 8000.0
RADIUS_PX = WIN_SIZE // 2 - 24
MIN_TRAIL_STEP = 60.0
MAX_TRAIL_POINTS = 6000
VERT_SAME_LEVEL = 1000  # 高度差在此以内算同一层
VERT_SKIP = 12000       # 高度差超过此值不显示（不同层洞穴）
SAMPLE = "#7ee787"       # 样本点颜色（绿：与蓝色路线、红色异常区分）
NEAR_EXPAND = 0.62    # 近处放大指数（<1 放大中心区域）
MERGE_UNITS = 250.0   # 相距小于此值的异常合并为一个点
REFRESH_MS = 50          # 绘制频率 20fps
READ_SEC = 0.15          # 数据读取间隔（秒）

FRESH_SEC = 5.0        # 数据多久算新鲜
STALE_HIDE_SEC = 20.0  # 数据多久没更新就隐藏窗口
STALE_EXIT_SEC = 120.0 # 数据多久没更新就退出进程（由游戏内脚本负责下次拉起）

BG = "#0b0f14"
RING = "#2a3a4a"
TRAIL = "#3fa9f5"
PLAYER = "#ffffff"
ANOMALY = "#ff3b30"
HINT = "#556677"


def read_radar(path):
    try:
        with open(path, "r", encoding="utf-8", errors="ignore") as f:
            lines = f.read().splitlines()
    except OSError:
        return None, []

    player = None
    anomalies = []
    samples = []
    for ln in lines:
        parts = ln.split()
        if len(parts) >= 4 and parts[0] == "P":
            try:
                x, y, z = float(parts[1]), float(parts[2]), float(parts[3])
                yaw = float(parts[4]) if len(parts) >= 5 else None
                player = (x, y, z, yaw)
            except ValueError:
                pass
        elif len(parts) >= 3 and parts[0] == "A":
            try:
                az = float(parts[3]) if len(parts) >= 4 else None
                anomalies.append((float(parts[1]), float(parts[2]), az))
            except ValueError:
                pass
        elif len(parts) >= 3 and parts[0] == "S":
            try:
                sz = float(parts[3]) if len(parts) >= 4 else None
                samples.append((float(parts[1]), float(parts[2]), sz))
            except ValueError:
                pass
    return player, anomalies, samples


GWL_EXSTYLE = -20
WS_EX_LAYERED = 0x00080000
WS_EX_TRANSPARENT = 0x00000020


def _hwnd(root):
    """Tk 的 winfo_id 是子窗口，取父窗口才是真正的顶层窗口。"""
    import ctypes
    h = root.winfo_id()
    parent = ctypes.windll.user32.GetParent(h)
    return parent or h


def set_clickthrough(root, enable):
    import ctypes
    h = _hwnd(root)
    u = ctypes.windll.user32
    ex = u.GetWindowLongW(h, GWL_EXSTYLE)
    if enable:
        ex |= WS_EX_LAYERED | WS_EX_TRANSPARENT
    else:
        ex &= ~WS_EX_TRANSPARENT
    u.SetWindowLongW(h, GWL_EXSTYLE, ex)


def key_pressed(vk):
    import ctypes
    return bool(ctypes.windll.user32.GetAsyncKeyState(vk) & 0x8000)


UI_PATH = os.path.join(_app_dir(), "ui.json")


def load_ui():
    try:
        with open(UI_PATH, "r", encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return {}


def file_age(path):
    try:
        return time.time() - os.path.getmtime(path)
    except OSError:
        return 1e9


def load_trail():
    try:
        with open(TRAIL_PATH, "r", encoding="utf-8") as f:
            return [tuple(p) for p in json.load(f)]
    except Exception:
        return []


def save_trail(trail):
    try:
        with open(TRAIL_PATH, "w", encoding="utf-8") as f:
            json.dump(trail[-MAX_TRAIL_POINTS:], f)
    except Exception:
        pass


class RadarOverlay:
    def __init__(self, force_show=False):
        self.root = tk.Tk()
        self.root.overrideredirect(True)
        self.root.attributes("-topmost", True)
        self.root.attributes("-alpha", 0.88)
        self.root.configure(bg=BG)

        sw = self.root.winfo_screenwidth() or 1920
        ui = load_ui()
        self.win_x = ui.get("x", max(0, sw - WIN_SIZE - 20))
        self.win_y = ui.get("y", 60)
        self.root.geometry(f"{WIN_SIZE}x{WIN_SIZE}+{self.win_x}+{self.win_y}")

        self.canvas = tk.Canvas(self.root, width=WIN_SIZE, height=WIN_SIZE,
                                bg=BG, highlightthickness=0)
        self.canvas.pack(fill="both", expand=True)

        self.trail = load_trail()
        self.last_saved = time.time()
        self.last_read = 0.0
        self.target = None
        self.cur = None
        self.anoms = []
        self.drag_origin = None
        self.range_units = ui.get("range", RANGE_UNITS)
        self.heading_up = True       # True=朝向朝上（地图随视角旋转）；False=北向朝上（箭头旋转）
        self.suppressed = False      # 本局已被手动关闭
        self.clickthrough = True     # 默认鼠标穿透
        self._f8_down = False
        self.shown = True

        self.canvas.create_text(WIN_SIZE - 16, 12, text="×", fill="#8899aa",
                                font=("Consolas", 14), tags=("close",))
        self.canvas.tag_bind("close", "<Button-1>", self.on_close)

        self.canvas.create_text(22, 12, text="朝向" if self.heading_up else "北向",
                                fill=HINT, font=("Consolas", 9), tags=("mode",))
        self.canvas.create_text(WIN_SIZE / 2, 12, text="穿透", fill="#3d4f5e",
                                font=("Consolas", 8), tags=("ct",))
        self.canvas.tag_bind("mode", "<Button-1>", lambda e: self.toggle_mode())

        self.canvas.bind("<Button-1>", self.on_press)
        self.canvas.bind("<B1-Motion>", self.on_drag)
        self.canvas.bind("<MouseWheel>", self.on_wheel)
        self.root.bind("<Key-r>", lambda e: self.toggle_mode())
        self.root.bind("<Key-R>", lambda e: self.toggle_mode())

        if not force_show:
            self.root.withdraw()
            self.shown = False

        self.root.after(REFRESH_MS, self.tick)

    # ---------- 显隐 ----------
    def set_shown(self, want):
        if want and not self.shown:
            self.root.deiconify()
            self.root.update_idletasks()
            self.root.geometry(f"{WIN_SIZE}x{WIN_SIZE}+{self.win_x}+{self.win_y}")
            # 钉回用户自己摆放的位置（映射后被系统挪位的兜底）
            self.root.after(50, lambda: self.root.geometry(f"+{self.win_x}+{self.win_y}"))
            self.root.attributes("-topmost", True)
            set_clickthrough(self.root, self.clickthrough)
            self.shown = True
        elif not want and self.shown:
            self.root.withdraw()
            self.shown = False

    # ---------- 交互 ----------
    def on_close(self, event):
        # Shift + × 彻底退出；普通 × 仅本局隐藏
        if event.state & 0x0001:
            save_trail(self.trail)
            self.root.destroy()
            return
        self.suppressed = True
        self.set_shown(False)

    def toggle_mode(self):
        self.heading_up = not self.heading_up
        self.canvas.itemconfigure("mode", text="朝向" if self.heading_up else "北向")

    def toggle_clickthrough(self):
        self.clickthrough = not self.clickthrough
        set_clickthrough(self.root, self.clickthrough)
        self.canvas.itemconfigure("ct", text="穿透" if self.clickthrough else "编辑",
                                  fill="#3d4f5e" if self.clickthrough else "#c9a227")
        if not self.clickthrough:
            self.root.attributes("-topmost", True)

    def save_ui(self):
        try:
            with open(UI_PATH, "w", encoding="utf-8") as f:
                json.dump({"x": self.win_x, "y": self.win_y,
                           "range": self.range_units}, f)
        except OSError:
            pass

    def on_press(self, e):
        self.drag_origin = (e.x_root, e.y_root,
                            self.root.winfo_x(), self.root.winfo_y())

    def on_drag(self, e):
        if not self.drag_origin:
            return
        x0, y0, wx, wy = self.drag_origin
        self.win_x = wx + e.x_root - x0
        self.win_y = wy + e.y_root - y0
        self.root.geometry(f"+{self.win_x}+{self.win_y}")
        self.save_ui()

    def on_wheel(self, e):
        factor = 0.85 if e.delta > 0 else 1.18
        self.range_units = max(4000.0, min(200000.0, self.range_units * factor))
        self.save_ui()

    # ---------- 坐标变换 ----------
    def to_screen(self, dx, dy, yaw_deg):
        """世界增量 → 屏幕增量。

        UE 坐标系：X 前、Y 右、Z 上；yaw 从 +X 转向 +Y。
        朝向朝上模式：把世界向量分解到「前方/右侧」两个基上，前方映射到屏幕上方，
        右侧映射到屏幕右方。即 screen = (右分量, -前分量)。
        """
        if self.heading_up and yaw_deg is not None:
            a = math.radians(yaw_deg)
            ca, sa = math.cos(a), math.sin(a)
            fwd = dx * ca + dy * sa          # 沿朝向的分量
            right = -dx * sa + dy * ca       # 沿右向的分量
            return right, -fwd
        return dx, -dy

    # ---------- 主循环 ----------
    def _merge(self, items):
        """把世界坐标相距很近的异常合并，避免同一异常的多层实体画出多个点。"""
        out = []
        for it in items:
            ax, ay = it[0], it[1]
            az = it[2] if len(it) > 2 else None
            hit = False
            for o in out:
                if math.hypot(ax - o[0], ay - o[1]) < MERGE_UNITS:
                    hit = True
                    break
            if not hit:
                out.append((ax, ay, az))
        return out

    def _lerp_angle(self, a, b, t):
        d = (b - a + 180.0) % 360.0 - 180.0
        return a + d * t

    def _smoothed(self):
        tgt = self.target
        if tgt is None:
            return None
        if self.cur is None:
            self.cur = tgt
            return self.cur
        a = 0.35
        cx, cy, _cz, cyaw = self.cur
        tx, ty, tz, tyaw = tgt
        if cyaw is not None and tyaw is not None:
            yaw = self._lerp_angle(cyaw, tyaw, a)
        else:
            yaw = tyaw if tyaw is not None else cyaw
        self.cur = (cx + (tx - cx) * a, cy + (ty - cy) * a, tz, yaw)
        return self.cur

    def tick(self):
        now = time.time()

        # F8 切换鼠标穿透（全局轮询，不需要窗口焦点）
        down = key_pressed(0x77)
        if down and not self._f8_down:
            self.toggle_clickthrough()
        self._f8_down = down

        # 数据读取降到 ~150ms 一次；绘制保持 20fps，中间用插值补顺
        if now - self.last_read >= READ_SEC:
            self.last_read = now
            age = file_age(RADAR_PATH)

            if age > STALE_EXIT_SEC:
                save_trail(self.trail)
                self.root.destroy()
                return

            if age > STALE_HIDE_SEC:
                self.suppressed = False
                self.set_shown(False)
            elif age < FRESH_SEC and not self.suppressed:
                self.set_shown(True)

            if self.shown:
                player, anomalies, samples = read_radar(RADAR_PATH)
                if player:
                    self.target = player
                self.anoms = anomalies
                self.samples = samples

        if self.shown:
            self.draw(self._smoothed(), self.target, self.anoms)

        if time.time() - self.last_saved > 5:
            save_trail(self.trail)
            self.last_saved = time.time()

        self.root.after(REFRESH_MS, self.tick)

    def draw(self, disp, raw, anomalies):
        c = self.canvas
        c.delete("dyn")
        cx = cy = WIN_SIZE / 2

        for frac in (0.5, 1.0):
            r = RADIUS_PX * frac
            c.create_oval(cx - r, cy - r, cx + r, cy + r,
                          outline=RING, tags="dyn")
        c.create_text(cx, cy + RADIUS_PX + 10,
                      text=f"{int(self.range_units / 100)}m",
                      fill=HINT, font=("Consolas", 8), tags="dyn")

        if not disp:
            c.create_text(cx, cy, text="等待数据…", fill="#667788",
                          font=("Consolas", 10), tags="dyn")
            return

        px, py, pz, yaw = disp
        s = RADIUS_PX / self.range_units

        # 轨迹点用原始坐标记录，避免插值造成漂移
        if raw:
            rx, ry = raw[0], raw[1]
            if not self.trail:
                self.trail.append((rx, ry))
            else:
                lx, ly = self.trail[-1]
                if math.hypot(rx - lx, ry - ly) >= MIN_TRAIL_STEP:
                    self.trail.append((rx, ry))
                    if len(self.trail) > MAX_TRAIL_POINTS:
                        self.trail = self.trail[-MAX_TRAIL_POINTS:]

        pts = []
        for tx, ty in self.trail[-2000:]:
            sx, sy = self.to_screen((tx - px) * s, (ty - py) * s, yaw)
            if abs(sx) < RADIUS_PX + 8 and abs(sy) < RADIUS_PX + 8:
                pts.extend([cx + sx, cy + sy])
        if len(pts) >= 4:
            c.create_line(*pts, fill=TRAIL, width=2, tags="dyn")

        if self.heading_up or yaw is None:
            ang = -math.pi / 2
        else:
            ang = -math.radians(yaw)
        L = 11
        p1 = (cx + L * math.cos(ang), cy + L * math.sin(ang))
        p2 = (cx + 7 * math.cos(ang + 2.5), cy + 7 * math.sin(ang + 2.5))
        p3 = (cx + 7 * math.cos(ang - 2.5), cy + 7 * math.sin(ang - 2.5))
        c.create_polygon(*p1, *p2, *p3, fill=PLAYER, outline="", tags="dyn")

        near_count = 0
        other_level = 0
        for idx, item in enumerate(self._merge(anomalies)):
            ax, ay = item[0], item[1]
            az = item[2] if len(item) > 2 else None
            dz = (az - pz) if (az is not None and pz is not None) else 0.0
            if abs(dz) > VERT_SKIP:
                continue
            if abs(dz) > VERT_SAME_LEVEL:
                other_level += 1
            sx, sy = self.to_screen((ax - px) * s, (ay - py) * s, yaw)
            d = math.hypot(sx, sy)

            if d <= RADIUS_PX:
                # 近处非线性放大：距离越近放得越多，但方向连续，不会绕着中心甩
                if d > 0.5:
                    r2 = RADIUS_PX * (d / RADIUS_PX) ** NEAR_EXPAND
                    sx, sy = sx / d * r2, sy / d * r2
                else:
                    a = idx * 2.39996
                    sx, sy = math.cos(a) * 10, math.sin(a) * 10
                if d < RADIUS_PX * 0.25:
                    near_count += 1
                if abs(dz) > VERT_SAME_LEVEL:
                    c.create_oval(cx + sx - 5, cy + sy - 5, cx + sx + 5, cy + sy + 5,
                                  fill="", outline=ANOMALY, width=2, tags="dyn")
                else:
                    c.create_oval(cx + sx - 5, cy + sy - 5, cx + sx + 5, cy + sy + 5,
                                  fill=ANOMALY, outline=BG, width=1, tags="dyn")
            else:
                k = RADIUS_PX / d
                ex, ey = cx + sx * k, cy + sy * k
                c.create_oval(ex - 2, ey - 2, ex + 2, ey + 2,
                              fill="#7a1a14", outline="", tags="dyn")

        sample_near = 0
        for ax, ay, az in getattr(self, "samples", []) or []:
            dz = (az - pz) if (az is not None and pz is not None) else 0.0
            if abs(dz) > VERT_SKIP:
                continue
            sx, sy = self.to_screen((ax - px) * s, (ay - py) * s, yaw)
            d = math.hypot(sx, sy)
            if d <= RADIUS_PX:
                if d > 0.5:
                    r2 = RADIUS_PX * (d / RADIUS_PX) ** NEAR_EXPAND
                    sx, sy = sx / d * r2, sy / d * r2
                sample_near += 1
                r = 4
                c.create_polygon(cx + sx, cy + sy - r, cx + sx + r, cy + sy,
                                 cx + sx, cy + sy + r, cx + sx - r, cy + sy,
                                 fill=SAMPLE, outline=BG, width=1, tags="dyn")
            else:
                k = RADIUS_PX / d
                ex, ey = cx + sx * k, cy + sy * k
                c.create_polygon(ex, ey - 3, ex + 3, ey, ex, ey + 3, ex - 3, ey,
                                 fill=SAMPLE, outline="", tags="dyn")

        if near_count or other_level or sample_near:
            parts = []
            if near_count:
                parts.append(f"近处 {near_count}")
            if other_level:
                parts.append(f"异层 {other_level}")
            if sample_near:
                parts.append(f"样本 {sample_near}")
            c.create_text(WIN_SIZE - 8, WIN_SIZE - 12, anchor="e",
                          text="  ".join(parts), fill=ANOMALY,
                          font=("Consolas", 8), tags="dyn")


        # 北向标记：用来确认地图确实在旋转
        if yaw is not None:
            nx, ny = self.to_screen(0.0, 1.0, yaw)
            norm = math.hypot(nx, ny) or 1.0
            r = RADIUS_PX - 6
            c.create_text(cx + nx / norm * r, cy + ny / norm * r,
                          text="N", fill="#8fb3c9", font=("Consolas", 8, "bold"),
                          tags="dyn")

        yaw_txt = f"{yaw:.0f}°" if yaw is not None else "--"
        c.create_text(8, WIN_SIZE - 12, anchor="w",
                      text=f"{px:.0f}, {py:.0f}  {yaw_txt}",
                      fill=HINT, font=("Consolas", 8), tags="dyn")

    def run(self):
        self.root.mainloop()


def acquire_single_instance():
    """已有实例在跑就直接退出，避免游戏每次启动都多开一个窗口。"""
    try:
        with open(LOCK_PATH, "r", encoding="utf-8") as f:
            pid = int(f.read().strip())
        import ctypes
        h = ctypes.windll.kernel32.OpenProcess(0x1000, False, pid)
        if h:
            ctypes.windll.kernel32.CloseHandle(h)
            return False
    except Exception:
        pass
    try:
        with open(LOCK_PATH, "w", encoding="utf-8") as f:
            f.write(str(os.getpid()))
    except OSError:
        pass
    return True


def selftest():
    player, anomalies, samples = read_radar(RADAR_PATH)
    print("radar.txt:", RADAR_PATH)
    print("存在:", os.path.exists(RADAR_PATH))
    print("数据年龄(秒): %.1f" % file_age(RADAR_PATH))
    print("玩家(含朝向):", player)
    print("异常数量:", len(anomalies))


if __name__ == "__main__":
    if "--selftest" in sys.argv:
        selftest()
    else:
        if not acquire_single_instance():
            sys.exit(0)
        RadarOverlay(force_show="--show" in sys.argv).run()
