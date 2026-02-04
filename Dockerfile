FROM alpine

# Download and install websocketd binary
RUN apk add --no-cache wget unzip && \
    wget -q -O /tmp/websocketd.zip https://github.com/joewalnes/websocketd/releases/download/v0.4.1/websocketd-0.4.1-linux_amd64.zip && \
    unzip -q /tmp/websocketd.zip -d /tmp && \
    mv /tmp/websocketd /usr/local/bin/websocketd && \
    chmod +x /usr/local/bin/websocketd && \
    rm -rf /tmp/websocketd.zip /tmp/websocketd && \
    apk del wget unzip

CMD ["websocketd", "--port=8080", "--staticdir=/www", "cat"]
