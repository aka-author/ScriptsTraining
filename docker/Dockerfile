# Сборка документации: Pandoc, Java, PlantUML, Make, Ant, TeX, libxml2, librsvg.
# См. C:\autodocs\samples-2026-06\tools-used.txt
#
# Сборка (контекст — C:\autodocs):
#   docker build -f samples-2026-12-dev/docker/Dockerfile -t autodocs-build:latest C:\autodocs
# Пример: make -C /work/samples-2026-12/05-DOCX-XSLT/tools/make all

FROM ubuntu:24.04

ARG PLANTUML_VERSION=1.2026.2

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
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
        zip \
        unzip \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/plantuml \
    && curl -fsSL -o "${PLANTUML_JAR}" \
        "https://github.com/plantuml/plantuml/releases/download/v${PLANTUML_VERSION}/plantuml-${PLANTUML_VERSION}.jar"

RUN printf '%s\n' \
        '#!/bin/sh' \
        'exec java -jar /opt/plantuml/plantuml.jar "$@"' \
        > /usr/local/bin/plantuml \
    && chmod +x /usr/local/bin/plantuml

RUN mkdir -p /opt/saxon \
    && curl -fsSL -o /opt/saxon/saxon9.jar \
        "https://repo1.maven.org/maven2/net/sf/saxon/Saxon-HE/9.9.1-8/Saxon-HE-9.9.1-8.jar"

ARG samples_tree_stamp=2026-12-12
COPY samples-2026-12 /work/samples-2026-12
COPY samples-2026-12-dev /work/samples-2026-12-dev

WORKDIR /work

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
    && unzip -v | head -n 1 \
    && zip -v | head -n 1 \
    && test -f /opt/saxon/saxon9.jar \
    && test -d /work/samples-2026-12/01-publish-doc/content \
    && test -d /work/samples-2026-12/05-DOCX-XSLT/tools/make