# Camera-Centered 3D Hand Pointing Demo

基于普通 RGB 摄像头的手势指向、目标检测与 Camera-space 三维定位 Demo。系统使用 MediaPipe 21 点手部关键点恢复食指相对三维姿态，用单目场景深度估计手和目标的全局位置，并输出三维指向射线、粗粒度方向区域、目标类别及距离。

## 交付内容

- `last_app.py`：推荐运行的统一演示入口；
- `app.py`：原三杯 Demo，保留用于回归对照；
- `src/`：手部、深度、目标检测、三维几何与融合代码；
- `evaluation/`：Z=0 与 3D pointing 独立评测工具；
- `tests/`：单元测试和回归测试；
- `tools/`：摄像头检测、模型检查和棋盘格标定工具；
- `configs/`：运行配置与不绑定设备的示例参数。

虚拟环境、模型权重、缓存、视频、日志和真人评测报告不进入 Git 仓库。

## 系统要求

- Windows 10/11；
- Python 3.12（64 位）；
- RGB 摄像头，推荐支持 1280×720；
- 首次安装和下载模型时需要联网；
- NVIDIA GPU 可加速，但不是启动项目的硬性条件。

## 首次安装

在 Windows PowerShell 中执行：

```powershell
git clone https://github.com/cavallarinmaurizio371-collab/all.git
cd all
powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\download_models.ps1
```

依赖、模型和缓存均保存在当前项目目录，不做全局 `pip install`。模型没有提交到 GitHub，首次下载时间取决于网络。

## 新电脑必须重新标定摄像头

相机内参只对“标定时使用的摄像头、分辨率和焦距状态”有效。仓库不会携带开发电脑的真实内参；换电脑或摄像头后必须先标定，不能直接复用别人的参数。

准备 9×6 个内角点、方格边长 25 mm 的棋盘格，保持摄像头分辨率为 1280×720，然后执行：

```powershell
.\.venv\Scripts\python.exe .\tools\calibrate_camera.py --camera 0 --columns 9 --rows 6 --square-size-mm 25 --minimum-samples 15
```

操作方法：

1. 棋盘格完整出现在画面中，界面显示 `FOUND` 后按空格采集；
2. 分别采集正面、左倾、右倾、上倾、下倾、近距离和远距离姿态；
3. 至少取得 15 张有效图，建议 20～25 张；
4. 按 `C` 计算并保存标定结果；
5. 结果写入本机生成的 `configs/camera_intrinsics_phase2a.json`，该文件默认不会提交到 Git。

如果使用的不是 0 号摄像头，将标定命令和运行命令中的编号同时改为同一个值。若摄像头不支持 1280×720，需要同时修改 `configs/default.yaml` 与 `configs/last_app.yaml` 的分辨率，并重新标定。

## 运行统一 Demo

完成模型下载和相机标定后：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\run.ps1 --depth metric --camera 0
```

也可直接运行：

```powershell
.\.venv\Scripts\python.exe .\last_app.py --depth metric --camera 0
```

快捷键：`M` 切换镜像显示，`D` 显示调试信息，`R` 重置时序状态，`Q` 或 `Esc` 退出。镜像只影响显示，不改变内部 Camera-space 坐标和左右判断。

## 运行测试

```powershell
.\.venv\Scripts\python.exe -m pytest -q -p no:cacheprovider
```

摄像头和模型的独立检查：

```powershell
.\.venv\Scripts\python.exe .\tools\camera_test.py
.\.venv\Scripts\python.exe .\tools\test_hand.py
.\.venv\Scripts\python.exe .\tools\test_detector.py
.\.venv\Scripts\python.exe .\tools\test_depth.py
```

## 三维方法摘要

```text
MediaPipe hand world landmarks
  -> MCP/PIP/DIP/TIP PCA/TLS finger axis
  -> 21-point solvePnP rotation
  -> Camera-space direction

Scene metric depth
  -> robust palm anchor depth
  -> Camera-space global anchor
  -> reconstructed fingertip ray origin
```

方向和距离相互解耦：场景深度只负责手整体离摄像头多远，不再用 `TIP/PIP` 两个场景深度值决定食指朝前还是朝后。

## 已知限制

- 单目深度受光线、材质和场景影响，距离是估计值，不能替代深度相机；
- 更换摄像头、分辨率或焦距状态后必须重新标定；
- 默认目标类别在 `configs/last_app.yaml` 中配置，可改为 COCO 支持的类别；
- 透明杯、反光物体和严重遮挡可能导致目标漏检；
- 公司网络若限制 Hugging Face、Google Storage 或 PyTorch 下载，需要网络管理员放行或离线复制模型目录。

## License

本项目使用 MIT License，详见 `LICENSE`。
