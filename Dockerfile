FROM python:3.12-slim

ARG USER_ID=1000
ARG GROUP_ID=1000

RUN groupadd -g ${GROUP_ID} hostuser && \
    useradd -u ${USER_ID} -g hostuser -m hostuser

WORKDIR /agent
RUN mkdir -p /agent/workspace

RUN apt-get update && apt-get install -y curl bash && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL https://gh.io/copilot-install | bash

USER hostuser

CMD ["copilot"]