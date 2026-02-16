FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    swi-prolog \
    curl \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Start server, then block forever so container keeps running
CMD ["swipl", "-q", "-f", "none", "-g", "consult('/app/server.pl'), server:server(3050), thread_get_message(_)"]
