FROM scratch AS assets

ARG NAUMEN_SRC="https://s3.twcstorage.ru/7dedb5a4-d2e044ba-4ddd-4841-9161-1e253084f865/sdng-war-4.20.0.9-latest.war"
ARG JAVA_DISTR="https://s3.twcstorage.ru/7dedb5a4-d2e044ba-4ddd-4841-9161-1e253084f865/OpenJDK21U-jdk_x64_linux_hotspot_21.0.1_12.tar.gz"
ARG TOMCAT_SRC="https://s3.twcstorage.ru/7dedb5a4-d2e044ba-4ddd-4841-9161-1e253084f865/apache-tomcat-10.1.39-naumen-linux.tar.gz"

ADD --checksum=sha256:91ab592c1eeb9934a9274560d7cd1219131587b9e4f205c674e00c0c787ae13b $NAUMEN_SRC /sdng.war
ADD --checksum=sha256:1a6fa8abda4c5caed915cfbeeb176e7fbd12eb6b222f26e290ee45808b529aa1 $JAVA_DISTR /java.tar.gz
ADD --checksum=sha256:34f4524abac2fb202d4ef7ed3c21f73c595b7b637df233ab9575f1a8298905a3 $TOMCAT_SRC /tomcat.tar.gz

FROM alpine:latest

# ENV DEBIAN_FRONTEND noninteractive

RUN apk --no-progress --purge --no-cache upgrade \
    && apk --no-progress --purge --no-cache add --upgrade \
    curl \
    wget \
    openssh \
    zip \
    wget \
    tar \
    bash \
    fontconfig \
    msttcorefonts-installer \
    && apk --no-progress --purge --no-cache upgrade \
    && rm -vrf /var/cache/apk/* \
    && curl --version


RUN apk add --force-overwrite alpine-baselayout-data
COPY software/sgerrand.rsa.pub /etc/apk/keys/sgerrand.rsa.pub
COPY software/glibc-2.32-r0.apk /opt/naumen/glibc-2.32-r0.apk
RUN apk add --allow-untrusted --force-overwrite /opt/naumen/glibc-2.32-r0.apk
ENV JAVA_HOME /opt/naumen/java
ENV PATH $PATH:/opt/naumen/java/bin
RUN rm /opt/naumen/glibc-2.32-r0.apk

# RUN useradd -m -d /home/nausd4 -s /bin/bash nausd4

RUN addgroup \
    --gid "1000" \
    "nausd4" \
    && adduser \
    --disabled-password \
    --gecos "" \
    --home "/home/nausd4" \
    --ingroup "nausd4" \
    --uid "1000" \
    nausd4

# RUN cat <<'EOF' > /etc/security/limits.d/nausd4.conf   
# nausd4 soft nproc 16384
# nausd4 hard nproc 16384
# nausd4 soft nofile 65535
# nausd4 hard nofile 65535
# EOF

RUN mkdir -p /opt/naumen/nausd4/logs/ /opt/naumen/nausd4/data/ /opt/naumen/nausd4/conf/ /opt/naumen/nausd4/default/data/ /opt/naumen/nausd4/default/logs/ /opt/naumen/nausd4/default/conf/
COPY conf/* /opt/naumen/nausd4/default/conf/

WORKDIR /opt/naumen

RUN chown -R nausd4:nausd4 /opt/naumen/nausd4/

RUN --mount=from=assets,target=/archives tar -oxzf /archives/java.tar.gz -C /opt/naumen/ && \ 
    mv /opt/naumen/jdk-21.0.1+12/ /opt/naumen/java/

RUN --mount=from=assets,target=/archives tar -oxzf /archives/tomcat.tar.gz -C /opt/naumen/nausd4/ && \
    mv /opt/naumen/nausd4/apache-tomcat-10.1.39 /opt/naumen/nausd4/tomcat/

RUN --mount=from=assets,target=/archives mkdir -p /opt/naumen/nausd4/deploy/2025-11-07/ && \
    cp /archives/sdng.war /opt/naumen/nausd4/deploy/2025-11-07/sdng-war-4.20.0.9.war && \
    cp /archives/sdng.war /opt/naumen/nausd4/tomcat/webapps/sd.war

RUN touch /opt/naumen/nausd4/logs/sdng.log && chmod 777 /opt/naumen/nausd4/logs/sdng.log
RUN chown -R nausd4:nausd4 /opt/naumen/

COPY maintenance/tomcat.css /opt/naumen/nausd4/tomcat/webapps/ROOT/
COPY maintenance/tomcat.svg /opt/naumen/nausd4/tomcat/webapps/ROOT/

COPY docker-entrypoint.sh .
RUN chmod +x /opt/naumen/docker-entrypoint.sh
RUN chown root:root /opt/naumen/docker-entrypoint.sh


ENTRYPOINT [ "/opt/naumen/docker-entrypoint.sh" ]