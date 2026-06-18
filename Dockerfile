FROM rocker/r-ver:4.6.0

RUN apt-get update && apt-get install -y \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev

RUN R -e "install.packages(c('Seurat','ggplot2','dplyr'))"

WORKDIR /app

COPY . .

CMD ["Rscript","scripts/05_normalization.R"]
