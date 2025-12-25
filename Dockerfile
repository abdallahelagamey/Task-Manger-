FROM ubuntu:latest
WORKDIR /app

RUN apt-get update && apt-get install -y \
    sysstat net-tools dialog procps coreutils dos2unix lm-sensors \
    && rm -rf /var/lib/apt/lists/*

COPY monitor.sh .
COPY dashboard.sh .
COPY report.sh .

RUN dos2unix *.sh && chmod +x *.sh
RUN touch system_metrics.log

CMD ["./dashboard.sh"]
