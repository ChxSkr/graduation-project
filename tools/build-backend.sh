#!/usr/bin/env bash
# 后端构建脚本（无 mvn 命令环境兜底）：JDK21 + Maven 3.9.6 直接引导 classworlds
#
# 用法：
#   bash tools/build-backend.sh            # 默认 clean package（需先停止 8080 后端，否则 jar 被占用）
#   bash tools/build-backend.sh compile    # 仅编译校验，不 clean、不打 jar，可在后端运行中执行
set -u
export PATH="/usr/bin:/bin:/c/Windows/System32:/c/Windows:$PATH"

GOAL="${1:-clean package}"

unset SERVER__PORT HTTP_PROXY HTTPS_PROXY http_proxy https_proxy 2>/dev/null || true

PROJ="C:/Users/developer/Desktop/Graduation_Project_Workspace"
MVN="$PROJ/tools/apache-maven-3.9.6"
JAVA="$PROJ/tools/jdk-21.0.9/bin/java.exe"
BOOT="$MVN/boot/plexus-classworlds-2.7.0.jar"

echo "GOAL  = $GOAL"
echo "JAVA  = $JAVA"
"$JAVA" -version 2>&1 | head -3

# shellcheck disable=SC2086
"$JAVA" -classpath "$BOOT" \
  -Dclassworlds.conf="$MVN/bin/m2.conf" \
  -Dmaven.home="$MVN" \
  -Dmaven.multiModuleProjectDirectory="$PROJ/campus-backend" \
  org.codehaus.plexus.classworlds.launcher.Launcher \
  -f "$PROJ/campus-backend/pom.xml" $GOAL -DskipTests -o
