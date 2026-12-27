"""Blender 장면 스크립트용 도우미. Blender 안에서 import 해서 쓴다 (5.x 기준, 5.3.1에서 확인).

장면 스크립트 맨 위:
    import sys, pathlib
    sys.path.insert(0, str(pathlib.Path.home() / ".claude/skills/blender-3d/scripts"))
    import blender_kit as kit
"""
import math
import shutil
import subprocess
import sys
from pathlib import Path

import bpy
from mathutils import Vector


def args():
    """`-- ` 뒤에 준 인자 목록 (예: blender ... -- preview)."""
    return sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []


def rgba(color):
    """'#RRGGBB' → Blender 가 쓰는 선형 색."""
    h = color.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return (*[x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c], 1.0)


def use_gpu():
    """Cycles 가 쓸 GPU 를 켠다. 없으면 CPU."""
    prefs = bpy.context.preferences.addons["cycles"].preferences
    for kind in ("OPTIX", "CUDA", "METAL", "HIP", "ONEAPI"):
        try:
            prefs.compute_device_type = kind
            prefs.refresh_devices()
        except (TypeError, RuntimeError):
            continue
        if any(d.type == kind for d in prefs.devices):
            for d in prefs.devices:
                d.use = d.type == kind
            bpy.context.scene.cycles.device = "GPU"
            return kind
    bpy.context.scene.cycles.device = "CPU"
    return "CPU"


def setup(width=1080, height=1920, fps=30, seconds=None, samples=64, transparent=False, background="#101014",
          preview=False):
    """장면을 비우고 렌더 설정을 한다. preview=True 면 절반 크기·낮은 샘플."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    print("렌더 장치:", use_gpu())
    s.cycles.samples = 16 if preview else samples
    s.cycles.use_denoising = True
    s.render.resolution_x, s.render.resolution_y = width, height
    s.render.resolution_percentage = 50 if preview else 100
    s.render.fps = fps
    s.render.film_transparent = transparent
    s.render.use_persistent_data = True
    s.frame_start, s.frame_end = 1, max(1, round((seconds or 1 / fps) * fps))
    s.view_settings.view_transform = "Standard"  # 지정한 색이 그대로 나오게. 사실적인 장면은 "AgX"
    world = bpy.data.worlds.new("World")
    s.world = world
    world.color = rgba(background)[:3]
    if not world.node_tree:
        world.use_nodes = True  # 4.x
    if world.node_tree:
        for n in world.node_tree.nodes:
            if n.type == "BACKGROUND":
                n.inputs["Color"].default_value = rgba(background)
    return s


def material(name, color, roughness=0.4, metallic=0.0, emission=0.0):
    m = bpy.data.materials.new(name)
    if not m.node_tree:
        m.use_nodes = True  # 4.x
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = rgba(color)
    b.inputs["Roughness"].default_value = roughness
    b.inputs["Metallic"].default_value = metallic
    if emission:
        b.inputs["Emission Color"].default_value = rgba(color)
        b.inputs["Emission Strength"].default_value = emission
    return m


def look_at(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat("-Z", "Y").to_euler()


def camera(location=(0, -8, 1.5), target=(0, 0, 0), lens=50):
    cam = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
    cam.data.lens = lens
    cam.location = location
    look_at(cam, target)
    bpy.context.collection.objects.link(cam)
    bpy.context.scene.camera = cam
    return cam


def lights(target=(0, 0, 0), power=1.0):
    """주광·보조광·뒤쪽 테두리광."""
    out = []
    for name, loc, watt, size in (("Key", (-4, -5, 5), 900, 3), ("Fill", (5, -4, 2), 300, 5), ("Rim", (2, 5, 5), 1000, 2)):
        light = bpy.data.objects.new(name, bpy.data.lights.new(name, "AREA"))
        light.data.energy, light.data.size, light.location = watt * power, size, loc
        look_at(light, target)
        bpy.context.collection.objects.link(light)
        out.append(light)
    return out


def text(body, font, size=1.0, depth=0.12, bevel=0.015, location=(0, 0, 0), mat=None):
    """세운 3D 글자. 한글은 font 에 한글 글꼴 파일(.ttf/.otf)을 반드시 준다."""
    if not Path(font).is_file():
        raise FileNotFoundError(f"글꼴 파일이 없습니다: {font}")
    c = bpy.data.curves.new("Text", "FONT")
    c.body, c.size, c.extrude, c.bevel_depth, c.bevel_resolution = body, size, depth, bevel, 3
    c.align_x, c.align_y = "CENTER", "CENTER"
    c.font = bpy.data.fonts.load(str(font))
    o = bpy.data.objects.new("Text", c)
    o.location, o.rotation_euler = location, (math.radians(90), 0, 0)
    if mat:
        c.materials.append(mat)
    bpy.context.collection.objects.link(o)
    return o


def animate(obj, path, keys, interpolation="BEZIER"):
    """keys = {초: 값}. path 는 'location', 'rotation_euler', 'scale' 등."""
    fps = bpy.context.scene.render.fps
    edit = bpy.context.preferences.edit
    before = edit.keyframe_new_interpolation_type
    edit.keyframe_new_interpolation_type = interpolation
    try:
        for t, value in keys.items():
            setattr(obj, path, value)
            obj.keyframe_insert(path, frame=1 + t * fps)
    finally:
        edit.keyframe_new_interpolation_type = before


def save_blend(path):
    p = Path(path).resolve()
    p.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(p))


def still(path, seconds=0.0):
    """PNG 한 장."""
    s = bpy.context.scene
    p = Path(path).resolve()
    p.parent.mkdir(parents=True, exist_ok=True)
    s.frame_set(1 + round(seconds * s.render.fps))
    s.render.image_settings.file_format = "PNG"
    s.render.image_settings.color_mode = "RGBA" if s.render.film_transparent else "RGB"
    s.render.filepath = str(p)
    bpy.ops.render.render(write_still=True)
    print("저장:", p)


def movie(path, resume=False):
    """프레임을 PNG 로 뽑고 ffmpeg 로 묶는다. 투명 배경이면 .mov(ProRes 4444), 아니면 .mp4.

    중간에 멈췄으면 resume=True 로 이미 뽑은 프레임을 건너뛴다. 장면을 고친 뒤에는 쓰지 않는다.
    """
    s = bpy.context.scene
    p = Path(path).resolve()
    want = ".mov" if s.render.film_transparent else ".mp4"
    if p.suffix != want:
        raise ValueError(f"이 장면은 {want} 로 저장해야 합니다: {p.name}")
    ffmpeg = shutil.which("ffmpeg")
    if not ffmpeg:
        raise RuntimeError("ffmpeg 를 찾지 못했습니다.")
    frames = p.parent / f"{p.stem}_frames"
    frames.mkdir(parents=True, exist_ok=True)
    if not resume:
        for old in frames.glob("f_*.png"):
            old.unlink()
    s.render.image_settings.file_format = "PNG"
    s.render.image_settings.color_mode = "RGBA" if s.render.film_transparent else "RGB"
    s.render.use_overwrite, s.render.use_placeholder = not resume, False
    s.render.filepath = str(frames / "f_####")
    bpy.ops.render.render(animation=True)
    codec = (["-c:v", "prores_ks", "-profile:v", "4444", "-pix_fmt", "yuva444p10le"] if want == ".mov"
             else ["-vf", "scale=trunc(iw/2)*2:trunc(ih/2)*2:out_color_matrix=bt709", "-c:v", "libx264", "-crf", "16",
                   "-pix_fmt", "yuv420p", "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709",
                   "-movflags", "+faststart"])
    subprocess.run([ffmpeg, "-nostdin", "-v", "error", "-y", "-framerate", str(s.render.fps), "-start_number", "1",
                    "-i", str(frames / "f_%04d.png"), *codec, str(p)], check=True)
    print("저장:", p)
