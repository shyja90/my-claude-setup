---
name: blender-3d
description: Blender를 화면 없이 파이썬 스크립트로 돌려 3D 장면을 만들고 PNG·MP4·투명 배경 MOV로 렌더한다. 한글 3D 글자, 로고·제품·오브젝트 회전, 3D 인트로, 쇼츠용 세로 3D 소재를 만들 때 쓴다. 사용자가 블렌더, Blender, 3D 렌더, 3D 글자·타이틀, 3D 애니메이션, .blend 파일 작업, GLB·OBJ·FBX 모델 렌더 등을 요청할 때 사용한다. 웹페이지에서 실시간으로 움직이는 3D는 Three.js를 쓴다.
---

# Blender 3D 장면 만들고 렌더하기

파이썬 스크립트로 장면을 만든다. 같은 스크립트를 다시 돌리면 같은 결과가 나오고, `.blend`도 남겨서 사용자가 직접 고칠 수 있게 한다.

## 1. 확인

```bash
blender --version
ffmpeg -version
```

`blender`가 없으면 `my-claude-setup`의 `setup.ps1`(Windows)이나 `setup.sh`(Mac)를 다시 실행하도록 안내한다.

## 2. 순서

1. 용도, 화면 비율, 길이, 배경(색 또는 투명)을 정한다. 말이 없으면 세로 1080×1920, 30fps.
2. 작업 폴더에 `scene.py`를 쓴다(아래 예시).
3. **미리보기 정지 이미지부터** 뽑아 직접 열어 본다. 처음·중간·끝 장면에서 잘림, 글자 깨짐, 너무 어둡거나 하얗게 날아간 곳을 확인하고 고친다.
4. 정지 이미지를 사용자에게 보여 주고 승인받은 뒤 최종 렌더한다. 미리보기 한 프레임 시간으로 전체 시간을 어림해 알린다.
5. 결과 영상에서 프레임을 뽑아 다시 확인한다.

## 3. 실행

```bash
blender -b --factory-startup --python-exit-code 1 --python scene.py -- preview
blender -b --factory-startup --python-exit-code 1 --python scene.py -- final
```

`--python-exit-code 1`을 빼면 스크립트가 실패해도 성공으로 끝나니 꼭 붙인다.

```python
import sys, math, pathlib
sys.path.insert(0, str(pathlib.Path.home() / ".claude/skills/blender-3d/scripts"))
import blender_kit as kit

final = "final" in kit.args()
FONT = r"C:\Windows\Fonts\malgunbd.ttf"   # Mac: /System/Library/Fonts/AppleSDGothicNeo.ttc

kit.setup(seconds=3, preview=not final, background="#1B2A6B")   # 투명 배경은 transparent=True
kit.camera(location=(0, -6, 0.8), target=(0, 0, 0))
kit.lights()
title = kit.text("안녕 3D", FONT, mat=kit.material("노랑", "#FFC400", metallic=0.2))
up = math.radians(90)
kit.animate(title, "rotation_euler", {0: (up, 0, math.radians(-35)), 1.0: (up, 0, 0)})

kit.save_blend("work/scene.blend")
if final:
    kit.movie("out/title.mp4")          # 투명 배경이면 "out/title.mov"
else:
    for t in (0, 0.5, 2.9):
        kit.still(f"work/preview_{t}.png", t)
```

## 4. 도우미 (`scripts/blender_kit.py`)

| 함수 | 하는 일 |
|---|---|
| `setup(width, height, fps, seconds, samples, transparent, background, preview)` | 장면 비우기, Cycles 렌더 설정, GPU 자동 선택. 맨 먼저 부른다 |
| `camera`, `look_at`, `lights` | 카메라, 방향 맞추기, 3점 조명 |
| `material(name, color, roughness, metallic, emission)` | 재질. 색은 `#RRGGBB` |
| `text(body, font, size, depth, ...)` | 세운 3D 글자 |
| `animate(obj, path, {초: 값}, interpolation)` | 키프레임. `BEZIER`, `LINEAR`, `BACK`, `BOUNCE` 등 |
| `still`, `movie`, `save_blend` | PNG, 영상, `.blend` 저장 |

이 밖의 것은 `bpy`를 직접 쓴다. 모델 불러오기: GLB는 `bpy.ops.import_scene.gltf(filepath=...)`, OBJ는 `bpy.ops.wm.obj_import(filepath=...)`.

## 5. 주의

- **한글은 글꼴 파일을 꼭 지정한다.** Blender 기본 글꼴에 맡기지 않는다. 상업용이면 글꼴 라이선스를 확인한다.
- 세로 화면은 좌우가 좁다. 글자가 양옆 안전 여백 안에 들어오는지 미리보기로 맞춘다(카메라 거리나 `size` 조절).
- 렌더가 중간에 멈췄으면 `kit.movie(..., resume=True)`로 이어서 한다. **장면을 고친 뒤에는 `resume`을 쓰지 않는다**(예전 프레임이 섞인다).
- 느리면 `samples`를 낮춘다. 실행 기록의 `렌더 장치:`가 `CPU`면 GPU를 못 쓰는 상태다.
- 인터넷의 옛 `bpy` 예제는 5.x에서 안 되는 것이 많다. 오류가 나면 속성 이름을 추측하지 말고 `dir()`이나 공식 문서로 확인한다.
- 사용자의 `.blend` 원본은 덮어쓰지 않고 새 이름으로 저장한다. 출처를 모르는 `.blend`는 `--disable-autoexec`를 붙여 연다.
- 쇼츠에 넣을 소재면 투명 배경 `.mov`로 뽑아 편집 스킬(`shorts-edit` 등)에 넘긴다.
