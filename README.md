# Docker Images

로보틱스 프로젝트를 위한 Docker 이미지 모음
ROS 2, CUDA, PyTorch 등을 포함한 개발 환경 제공

## 프로젝트 이미지

| Image                                                                                | GPU | CUDA   | Ubuntu | Release |
| ------------------------------------------------------------------------------------ | :-: | ------ | ------ | ------- |
| [apriltag-pose-ros2-humble](https://github.com/hhanoo/AprilTag_Pose_ROS2)            |  -  | -      | 22.04  | v3.4.2  |
| [gripper-manager](https://github.com/hhanoo/Gripper_manager)                         |  -  | -      | -      | v1.1.0  |
| [hand-eye-calibration-humble](https://github.com/hhanoo/hand-eye_calibration)        |  O  | 12.5.1 | 22.04  | v1.4.0  |
| [manipulator-manager](https://github.com/hhanoo/Manipulator_manager)                 |  -  | -      | 22.04  | v1.0.1  |
| [marker-pose-benchmark-humble](https://github.com/hhanoo/marker_pose_benchmark)      |  -  | -      | 22.04  | v2.0.0  |
| [poc-daekeum-humble](https://github.com/hhanoo/POC_Daekeum)                          |  O  | 12.1.1 | 22.04  | v2.0.0  |
| [poc-korea-mecha](https://github.com/hhanoo/POC_Korea_Mecha)                         |  O  | 12.1.1 | 20.04  | v2.0.2  |
| [project/poc-sfsc-conveyor-system](project/poc-sfsc-conveyor-system/)                |  O  | 12.1.1 | 22.04  | -       |
| [robust-marker-tending-humble](https://github.com/hhanoo/robust-marker-tending)      |  O  | 12.5.1 | 22.04  | v1.1.0  |
| [workcell-server-scara](https://github.com/hhanoo/workcell_server_scara)             |  -  | -      | 22.04  | v3.4.2  |
| [workcell-server-vision](https://github.com/hhanoo/workcell_server_vision)           |  -  | -      | 22.04  | v3.2.0  |
| [workcell-server-manipulator](https://github.com/hhanoo/workcell_server_manipulator) |  -  | -      | 22.04  | v3.2.2  |
| [workcell-server-toolchanger](https://github.com/hhanoo/workcell_server_toolchanger) |  -  | -      | 22.04  | v3.0.0  |

> 상세: **[hhanoo/project](project/README.md)** (Docker Hub 개요)

공개 저장소는 60일 동안 활동이 없으면 예약 실행이 꺼지며, GitHub 알림을 받으면 `gh workflow enable bump-image-refs.yml -R hhanoo/docker_images`로 다시 켭니다.

## 요구사항

- **Docker**: 최신 버전 권장
- **NVIDIA Docker** (GPU 이미지 사용 시): CUDA 지원을 위한 nvidia-container-toolkit 필요
