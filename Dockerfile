FROM rocker/r-ver:4.6.0

RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev

COPY requirements.txt /tmp/

RUN pip3 install -r /tmp/requirements.txt

RUN R -e "install.packages(c( \
'Seurat', \
'ggplot2', \
'dplyr', \
'future' \
))"

RUN R -e "install.packages('BiocManager')"

RUN R -e "BiocManager::install(c( \
'scran', \
'scuttle', \
'SingleR', \
'glmGamPoi' \
), ask=FALSE, update=FALSE)"

WORKDIR /app

COPY . .

CMD ["bash","run_sct.sh"]

