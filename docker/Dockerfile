# Сборка документации: Pandoc, Java, PlantUML, Make, Ant, TeX, libxml2, librsvg, Hermes Agent, Node.js, Git.
# См. info/software.md и C:\autodocs\samples-2026-06\tools-used.txt
#
# Сборка из корня репозитория autodocs (контекст — C:\autodocs):
#   docker build -f samples-2026-12-dev/docker/Dockerfile -t autodocs-build:latest C:\autodocs
# Исключения контекста — samples-2026-12-dev/docker/.dockerignore (рядом с этим Dockerfile).
# В контекст по .dockerignore входят samples-2026-12 и папка docker (см. .dockerignore);
# в образ в /work копируется только samples-2026-12.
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
        xsltproc \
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
        python3-pip \
        python3-venv \
        zip \
        unzip \
        git \
    && rm -rf /var/lib/apt/lists/*

# Node.js 20.x для примера 10-Docusaurus (Docusaurus 3 требует Node не ниже 20)
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && rm -rf /var/lib/apt/lists/*

# Hermes Agent: venv в /opt/hermes-venv, pip-пакет hermes-agent, hermes в /usr/local/bin
RUN python3 -m venv /opt/hermes-venv \
    && /opt/hermes-venv/bin/pip install --no-cache-dir --upgrade pip \
    && /opt/hermes-venv/bin/pip install --no-cache-dir hermes-agent \
    && ln -sf /opt/hermes-venv/bin/hermes /usr/local/bin/hermes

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

COPY samples-2026-12 /work/samples-2026-12

WORKDIR /work

RUN java -version \
    && pandoc --version | head -n 1 \
    && xmllint --version \
    && xsltproc --version \
    && rsvg-convert --version \
    && make --version | head -n 1 \
    && ant -version \
    && xelatex --version | head -n 1 \
    && plantuml -version \
    && mc --version | head -n 1 \
    && micro -version \
    && python3 --version \
    && node --version \
    && npm --version \
    && hermes --version \
    && git --version \
    && unzip -v | head -n 1 \
    && zip -v | head -n 1 \
    && test -f /opt/saxon/saxon9.jar \
    && test -d /work/samples-2026-12/01-publishing-docs/content \
    && test -d /work/samples-2026-12/05-DOCX-XSLT/tools/make \
    && test ! -d /work/samples-2026-12-dev