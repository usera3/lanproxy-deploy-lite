# lanproxy 低内存云服务器部署

这套脚本优先面向 `0.5G` 左右内存的 Linux 云服务器，默认不使用 Docker，也不在服务器上执行 Maven 构建。

默认特性：

- 直接复用本地已打包好的 `distribution/proxy-server-0.1`
- 自动安装 Java 运行时
- 自动注册 `systemd` 服务
- 默认低内存参数：`-Xms64m -Xmx192m`
- 首次安装时自动生成后台密码

## 推荐环境

- Ubuntu 20.04+ / Debian 11+
- CentOS 7+ / Rocky / AlmaLinux
- x86_64

## 本地打包

在当前仓库根目录执行：

```powershell
.\deploy\package-server-bundle.ps1
```

打包输出目录：

`deploy\out\lanproxy-server-bundle`

压缩后上传整个目录到云服务器，例如上传到：

`/root/lanproxy-server-bundle`

## GitHub 直接克隆部署

如果你把这套内容提交到自己的 GitHub 仓库，云服务器可以直接克隆后进入：

`deploy/cloneable/lanproxy-server-bundle`

然后执行：

```bash
chmod +x install.sh
./install.sh
```

## 服务器安装

进入上传后的目录执行：

```bash
chmod +x install.sh
./install.sh
```

## 可选环境变量

安装前可以通过环境变量覆盖默认值：

```bash
export LANPROXY_SERVER_PORT=4900
export LANPROXY_SSL_PORT=4993
export LANPROXY_CONFIG_PORT=8090
export LANPROXY_ADMIN_USER=admin
export LANPROXY_ADMIN_PASSWORD='your-strong-password'
export LANPROXY_JAVA_XMS=64m
export LANPROXY_JAVA_XMX=192m
./install.sh
```

## 安装后常用命令

```bash
systemctl status lanproxy-server
systemctl restart lanproxy-server
journalctl -u lanproxy-server -f
```

## 默认路径

- 安装目录：`/opt/lanproxy-server`
- 配置文件：`/opt/lanproxy-server/conf/config.properties`
- 日志目录：`/opt/lanproxy-server/logs`

## 端口说明

- `4900`：普通客户端连接端口
- `4993`：SSL 客户端连接端口
- `8090`：管理后台
- 另外还需要放行你自己映射出去的业务端口

## 0.5G 内存建议

- 保持 `LANPROXY_JAVA_XMX=192m` 或更低
- 尽量不要和过多重服务混跑
- 建议配一个小 swap，避免瞬时内存抖动
