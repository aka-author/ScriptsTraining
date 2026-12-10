# Сборка документации: Pandoc, Java, PlantUML, Make, Ant, TeX, libxml2, librsvg.
# См. C:\autodocs\samples-2026-06\tools-used.txt
#
# Сборка (контекст — C:\autodocs, в образ попадает только samples-2026-12):
#   docker build -f samples-2026-12-dev/docker/Dockerfile -t autodocs-build:latest C:\autodocs
# Пример внутри образа: /work/samples-2026-12/01-publish-doc (без -v с хоста).

FROM ubuntu:24.04

ARG PLANTUML_VERSION=1.2026.2

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=Europe/Moscow
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone
ENV PLANTUML_JAR=/opt/plantuml/plantuml.jar
ENV GRAPHVIZ_DOT=/usr/bin/dot

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        openjdk-21-jre-headless \
        pandoc \
        libxml2-utils \
        librsvg2-bin \
        make \
        ant \
        graphviz \
        texlive-xetex \
        texlive-latex-extra \
        texlive-lang-cyrillic \
        texlive-fonts-recommended \
        fonts-liberation \
        mc \
        micro \
        python3 \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/plantuml \
    && curl -fsSL -o "${PLANTUML_JAR}" \
        "https://github.com/plantuml/plantuml/releases/download/v${PLANTUML_VERSION}/plantuml-${PLANTUML_VERSION}.jar"

RUN printf '%s\n' \
        '#!/bin/sh' \
        'exec java -jar /opt/plantuml/plantuml.jar "$@"' \
        > /usr/local/bin/plantuml \
    && chmod +x /usr/local/bin/plantuml

COPY samples-2026-12 /work/samples-2026-12

WORKDIR /work/samples-2026-12

RUN java -version \
    && pandoc --version | head -n 1 \
    && xmllint --version \
    && rsvg-convert --version \
    && make --version | head -n 1 \
    && ant -version \
    && xelatex --version | head -n 1 \
    && plantuml -version \
    && mc --version | head -n 1 \
    && micro -version \
    && python3 --version \
    && test -d /work/samples-2026-12/01-publish-doc/content