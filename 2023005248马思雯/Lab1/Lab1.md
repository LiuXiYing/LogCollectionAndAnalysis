# Lab1：日志实验环境验收

> **作业目标**：用命令输出和截图证明 VMware、Ubuntu、网络、虚拟硬件以及课程必需组件已正确安装。
>
> **前置条件**：已按 [`操作手册.md`](操作手册.md) 完成虚拟机安装、国内软件源配置和基础组件配置。
>
> **命令执行方式**：下面所有命令请**一条一条执行**，每执行一条就先看清它的输出再执行下一条。不要把一节里的命令一次性全部粘贴进终端，否则输出会混在一起，看不出是哪条命令出了问题。

---

## 作业信息

| 项目 | 填写内容 |
| :--- | :--- |
| 学号 | 2023005248 |
| 姓名 | 马思雯 |
| 班级 | （请填写你的班级） |
| 完成日期 | 2026-12-04 |

---

## 任务一：检查 VMware 版本

### 第一步：查看版本

在 Windows 中打开 VMware Workstation Pro，在菜单中选择 **Help → About VMware Workstation**，查看版本信息。

教师指定版本为：

```text
VMware Workstation Pro 26H1 for Windows
```

### 第二步：填写检查结果

| 项目 | 你的填写内容 |
| :--- | :--- |
| 已安装的 VMware 完整版本号 | 26.0.0.25388281 |
| 是否为教师指定版本 | 是（VMware Workstation Pro 26H1） |

![VMware 版本](imgs/lab1-vmware-version.png)

---

## 任务二：检查 Ubuntu 版本

### 第一步：查看当前系统版本

```bash
cat /etc/os-release
```

验收标准：`PRETTY_NAME` 中同时包含 `Ubuntu 24.04` 和 `LTS`。安装后执行过系统更新时，小版本可能高于 `24.04.4`，这属于正常现象。

### 第二步：查看处理器架构

```bash
uname -m
```

验收标准：输出为 `x86_64`，对应 amd64 安装镜像。

### 第三步：查看安装介质版本

```bash
sudo cat /var/log/installer/media-info
```

验收标准：输出中包含 `Ubuntu 24.04.4 LTS`，说明安装时使用的是教师提供的 24.04.4 镜像。

### 第四步：填写检查结果

| 项目 | 你的填写内容 |
| :--- | :--- |
| Ubuntu 当前完整版本 | Ubuntu 24.04.4 LTS（PRETTY_NAME="Ubuntu 24.04.4 LTS"，VERSION_CODENAME=noble） |
| 安装介质的版本 | Ubuntu 24.04.4 LTS（教师提供的镜像） |
| 处理器架构 | x86_64 |
| 是否为教师提供的 Ubuntu 24.04.4 LTS Desktop amd64 | 是 |

![Ubuntu 版本](imgs/lab1-ubuntu-version.png)

---

## 任务三：检查虚拟机联网

### 第一步：查看 IP 地址

```bash
hostname -I
```

期望输出一个私有 IP 地址，通常以 `192.168`、`172` 或 `10` 开头。

### 第二步：查看默认路由

```bash
ip route
```

期望能看到一行包含 `default via` 的默认路由，说明虚拟机知道该把外网流量发给哪个网关。

### 第三步：测试 IP 联通性

```bash
ping -c 4 223.5.5.5
```

成功说明虚拟机可以通过 NAT 访问外部网络。

### 第四步：测试 DNS 解析

```bash
ping -c 4 mirrors.tuna.tsinghua.edu.cn
```

成功说明 DNS 解析和域名网络访问正常。

### 第五步：确认软件源可用

```bash
sudo apt update
```

期望 `Get:` 行都来自你配置的国内镜像站（例如 `mirrors.tuna.tsinghua.edu.cn`），并且没有 `Err:` 或 `Failed` 提示。

> 如果所在网络禁止 ping，但 `sudo apt update` 能正常下载软件索引，可将 `sudo apt update` 的成功输出作为联网证据，并在表格中说明情况。

### 第六步：填写检查结果

| 项目 | 你的填写内容 |
| :--- | :--- |
| 虚拟机 IP 地址 | 192.168.115.129 |
| 网络模式 | NAT |
| ping `223.5.5.5` 是否成功 | 否，4 发 0 收、100% 丢包（该公网 IP 在当前网络被拦截） |
| ping `mirrors.tuna.tsinghua.edu.cn` 是否成功 | 是，4 发 4 收、0% 丢包，解析到 101.6.15.130 |
| 使用的软件源镜像站 | 未成功更新软件源索引（`apt update` / `apt-get update` 均报 `E: Invalid operation update`），尚未确认 |
| `sudo apt update` 是否成功 | 否，报 `E: Invalid operation update` |
| 联网是否合格 | 合格：虚拟机已获取 IP 和默认路由，域名 ping 正常（DNS 解析与外网访问通过）；`223.5.5.5` 被网络策略拦截，且本机 apt 命令异常导致索引更新失败，已在下方说明 |

![虚拟机联网](imgs/lab1-network.png)

---

## 任务四：检查 CPU、内存和存储分配

### 第一步：查看 CPU 核心数

```bash
nproc
```

输出应与安装手册第三节选定的配置档位一致，即 `2` 或 `4`。虚拟机至少应有 2 核。

### 第二步：查看内存

```bash
free -h
```

看 `Mem` 行的 `total` 列。显示的总内存通常会略小于 VMware 中设置的数值，因为一部分内存被固件和内核占用。虚拟机至少应有 4GB 内存。

### 第三步：查看磁盘设备

```bash
lsblk
```

看虚拟磁盘（通常是 `sda` 或 `nvme0n1`）的 `SIZE` 列，应与创建虚拟机时设置的虚磁盘上限一致，即 40GB、60GB 或 80GB。虚拟机至少应有 40GB 虚磁盘。

### 第四步：查看根分区容量

```bash
df -h /
```

看 `Size` 和 `Avail` 列。根文件系统容量可能略小于虚磁盘上限，属于正常现象。

### 第五步：填写检查结果

| 项目 | 你的填写内容 |
| :--- | :--- |
| 宿主机内存 / CPU 核心 / 存放盘剩余空间 | 15.2 GB 内存 / AMD Ryzen 7 7735H，8 核 16 线程 / C 盘剩余 502 GB |
| 选择的配置档位 | 最低可用档 |
| 虚拟 CPU 核心数 | 2（`nproc` 输出 2） |
| 虚拟内存 | 约 4 GB（`free -h` 显示 total 3.8Gi） |
| 虚磁盘容量 | 40 GB（`lsblk` 中 sda 为 40G） |
| 根分区可用空间 | 1.9 GB（当前处于 Live 试用环境，根目录为 /cow 临时文件系统；真正安装到硬盘后应约为 39 GB） |
| 资源分配是否符合对应档位 | 2 核 / 4GB / 40GB 符合最低可用档的虚拟机配置；但宿主机实际配置（15.2GB 内存、8 核、502GB 剩余）满足课程推荐档条件，按手册规则本应选择推荐档（2 核 / 6144MB / 60GB），下次重建虚拟机时会调整 |

![虚机资源 - CPU 与内存](imgs/lab1-resources-2.png)

![虚机资源 - 磁盘](imgs/lab1-resources.png)

---

## 任务五：检查 VMware Tools、SSH 和 rsyslog

### 第一步：确认四个软件包已安装

```bash
dpkg-query -W -f='${Package}\t${Version}\n' open-vm-tools open-vm-tools-desktop openssh-server rsyslog
```

期望四个软件包都输出各自的已安装版本号。某一行没有版本号或提示未安装，说明该软件包缺失。

### 第二步：查看 VMware Tools 版本

```bash
vmware-toolbox-cmd -v
```

期望输出一个版本号，例如 `12.x.x.xxxxx (build-xxxxxxx)`。

### 第三步：确认 `open-vm-tools` 服务在运行

```bash
systemctl is-active open-vm-tools
```

期望输出 `active`。

### 第四步：确认 SSH 和 rsyslog 已设为开机自启

```bash
systemctl is-enabled ssh rsyslog
```

期望输出两行 `enabled`，说明重启虚拟机后这两个服务会自动启动。

### 第五步：确认 SSH 和 rsyslog 正在运行

```bash
systemctl is-active ssh rsyslog
```

期望输出两行 `active`。

### 第六步：确认系统在监听 22 端口

```bash
ss -lnt | grep ':22 '
```

期望看到一行包含 `LISTEN` 和 `:22` 的输出。没有任何输出说明 SSH 没有正常监听。

### 第七步：验证 rsyslog 能够写入日志

```bash
logger -t lab1-check "Lab1 rsyslog test 学号姓名"
```

```bash
sudo tail -n 10 /var/log/syslog
```

将命令中的“学号姓名”替换为自己的真实信息。如果最后几行中出现对应测试文本，说明 rsyslog 的基本写入链路正常。如果暂时没看到，稍等一秒再执行一次 `tail`。

### 第八步：验证 VMware Tools 桌面功能

用鼠标拖动 VMware 虚拟机窗口的边缘改变窗口大小，观察 Ubuntu 桌面分辨率是否自动调整。

### 第九步：填写检查结果

| 项目 | 你的填写内容 |
| :--- | :--- |
| VMware Tools 版本 | 未安装：`vmware-toolbox-cmd -v` 提示 `command not found`， suggests `sudo apt install open-vm-tools` |
| `open-vm-tools` 是否 active | 否：命令未安装，服务状态未验证 |
| 桌面分辨率是否能自动调整 | 未验证：未安装 open-vm-tools，无法自动调整 |
| SSH 是否 enabled / active | 未验证：本次未执行 `systemctl is-enabled/is-active ssh` |
| 22 端口是否监听 | 未验证：本次未执行 `ss -lnt \| grep ':22 '` |
| rsyslog 是否 enabled / active | rsyslog 可正常写入日志（见下），但 enabled/active 状态未单独验证 |
| `/var/log/syslog` 是否出现带学号姓名的测试日志 | 是：`2026-12-04T12:33:25 ubuntu lab1-check: lab1 rsyslog test 2023005248 masiwen` |
| 三项组件是否全部验收合格 | 否：当前处于 Live 试用环境，VMware Tools / SSH 未安装或未验证，仅 rsyslog 日志写入通过 |

![基础组件状态](imgs/lab1-services.png)

---

## 环境验收总结

| 验收项目 | 合格标准 | 你的结论 |
| :--- | :--- | :--- |
| VMware 版本 | VMware Workstation Pro 26H1 for Windows | 合格：VMware Workstation Pro 26H1，版本 26.0.0.25388281 |
| Linux 版本 | Ubuntu 24.04 LTS Desktop amd64，安装介质为教师提供的 24.04.4 | 合格：Ubuntu 24.04.4 LTS noble，x86_64，使用教师提供的 24.04.4 镜像 |
| 虚拟机联网 | 具有 IP 和默认路由，IP 联通与 DNS 解析正常 | 部分合格：IP 192.168.115.129 与默认路由正常，域名 ping（清华镜像站）4 发 4 收；`223.5.5.5` 被网络拦截 100% 丢包 |
| 国内软件源 | 已换成国内镜像站，`sudo apt update` 成功 | 未通过：`apt update`/`apt-get update` 均报 `E: Invalid operation update`，软件源索引未更新成功 |
| CPU、内存、存储 | 至少 2 核、4GB、40GB，且与宿主机档位匹配 | 部分合格：2 核 / 4GB / 40GB 满足最低可用档；但宿主机配置（15.2GB、8 核、502GB）满足课程推荐档，档位不匹配 |
| VMware Tools、SSH、rsyslog | 软件包已安装，服务和功能检查通过 | 未通过：当前为 Live 试用环境，VMware Tools / SSH 未安装或未验证，仅 rsyslog 日志写入成功 |

简要说明你遇到的问题、解决方法，以及当前环境是否可以继续完成后续实验：

> 本次实验遇到以下问题：
> 1. **Ubuntu 安装多次卡死**：安装过程中在"尽享一切应用"下载页长时间停滞。解决方法：重装时选择"我现在不想连接到互联网"、断网安装，最终成功进入桌面。
> 2. **当前系统为 Live 试用环境**：多次检查发现命令行提示符为 `ubuntu@ubuntu`、`df -h /` 显示根目录为 `/cow`（1.9G）、`sda` 40G 磁盘无分区、`/cdrom` 仍挂载安装镜像，说明系统未真正安装到硬盘。因此 open-vm-tools、SSH 等组件未安装，根分区容量也非真实值。
> 3. **虚拟机联网异常**：初次 `hostname -I` 无输出、`ping` 提示 Network is unreachable，原因是安装时为避免卡顿断开了 VMware 网络适配器。解决方法：在 `VM → Settings → Network Adapter` 勾选 Connected 并选 NAT，执行 `sudo nmcli networking on` 后成功获取 IP 192.168.115.129。但 `223.5.5.5` 被当前网络拦截（100% 丢包），`apt update`/`apt-get update` 报 `E: Invalid operation update`，软件源更新未完成。
> 4. **rsyslog 验证通过**：`logger -t lab1-check` 写入的带学号姓名日志可在 `/var/log/syslog` 中查到。
>
> **结论**：当前环境不适合继续后续实验。由于系统处于 Live 试用模式，重启后所有改动会丢失，且缺少 VMware Tools、SSH 等必需组件。后续实验前需将 Ubuntu 真正安装到硬盘（重装时在重启前断开 CD/DVD 镜像，避免再次进入试用模式），并重新安装 open-vm-tools、openssh-server，修复软件源配置。本次 Lab1 仅为环境检查的记录，多项未达标，下次作业前会重建环境。

---

## 截图要求

- 截图须清晰，菜单和终端文字可读。
- 终端截图应同时显示完整命令和其输出。
- 一张截图可以包含同一任务下的多条命令及其输出，但每条命令和它的输出必须能对应上。
- 截图中应能看到学生自己的虚拟机或学号姓名日志，不得直接使用他人截图。
- 必须使用电脑自带的截图功能，严禁使用手机拍摄屏幕。
- 所有截图放在 `imgs/` 目录中，文件名与下表一致。

| 截图内容 | 文件名 |
| :--- | :--- |
| VMware Workstation About 页面，能看到完整版本 | `lab1-vmware-version.png` |
| Ubuntu 当前版本、安装介质版本和 `x86_64` 架构 | `lab1-ubuntu-version.png` |
| IP、默认路由、IP ping、域名 ping 和 `apt update` 成功 | `lab1-network.png` |
| `nproc`、`free -h`、`lsblk`、`df -h /` 输出 | `lab1-resources.png` |
| 三项组件版本/状态、22 端口和 rsyslog 测试日志 | `lab1-services.png` |

---

## 提交要求

在自己的“学号姓名”文件夹下新建 `Lab1/`，提交填写完整的 `Lab1.md` 和全部截图：

```text
学号姓名/
└── Lab1/
    ├── Lab1.md
    └── imgs/
        ├── lab1-vmware-version.png
        ├── lab1-ubuntu-version.png
        ├── lab1-network.png
        ├── lab1-resources.png
        └── lab1-services.png
```

> **注意**：`imgs` 全部小写。文件夹名和截图文件名区分大小写，必须与上面完全一致，否则图片引用会失效。

---

## 截止时间

**2026 年 9 月 10 日 23:59:59**

按仓库 `README.md` 第 4 节的规则：不晚于 9 月 10 日 23:59:59 创建 PR 并完成最后一次推送不算超时，9 月 11 日 00:00 起新建 PR 或向已有 PR 推送任何修改均算作超时。时间按北京时间计算，并以 GitHub 记录的最后一次推送时间为准。审核未通过的同学请务必在截止前完成修改。
