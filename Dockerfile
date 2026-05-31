# draw.io 二次开发版 - 完全自主运行，可自由修改
# 构建: docker build -t drawio-custom:latest .
# 修改源码: 编辑 drawio 子目录后重新构建

FROM eclipse-temurin:11-jdk-jammy AS build

RUN apt-get update -y && \
    mkdir -p /usr/share/man/man1 && \
    apt-get install -y ant git unzip && \
    rm -rf /var/lib/apt/lists/*

# 克隆 draw.io 源码（可改为你的 fork 地址）
# 若 GitHub 不可达，请用 Dockerfile.local + 本地克隆的源码
ARG DRAWIO_REPO=https://github.com/jgraph/drawio.git
ARG DRAWIO_BRANCH=dev

WORKDIR /build
RUN git clone --depth 1 --branch ${DRAWIO_BRANCH} ${DRAWIO_REPO} drawio

# 在此阶段可注入自定义修改（COPY 自定义文件覆盖）
# COPY custom/ /build/drawio/

# 构建 WAR
WORKDIR /build/drawio/etc/build
RUN ant war

# 运行阶段
FROM tomcat:9.0-jdk11-temurin

RUN apt-get update -y && \
    apt-get install -y --no-install-recommends xmlstarlet unzip && \
    rm -rf /var/lib/apt/lists/*

# 部署 draw.io 到 /drawio 路径（便于 nginx 代理）
COPY --from=build /build/drawio/build/draw.war /tmp/
RUN mkdir -p $CATALINA_HOME/webapps/drawio && \
    unzip -q /tmp/draw.war -d $CATALINA_HOME/webapps/drawio && \
    rm /tmp/draw.war

# 复制 entrypoint（支持 DRAWIO_SERVER_URL 等配置）
COPY docker-entrypoint.sh /
RUN chmod 755 /docker-entrypoint.sh

ENV DRAWIO_OFFLINE_MODE=1
EXPOSE 8080 8443

ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["catalina.sh", "run"]
