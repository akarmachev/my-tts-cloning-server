# Dockerfile для XTTS Voice Cloning - Версия 11.0 ("The Downloader")
# Этот Dockerfile сам скачивает модель при первой сборке.

FROM ghcr.io/coqui-ai/tts-cpu

# Устанавливаем более надежный инструмент для скачивания - curl,
# а также git и git-lfs на случай, если они понадобятся для скачивания.
RUN apt-get update && apt-get install -y curl git git-lfs && git lfs install && rm -rf /var/lib/apt/lists/*

# Автоматически принимаем лицензионное соглашение.
ENV COQUI_TOS_AGREED=1

# Создаем папку для нашей модели
RUN mkdir -p /app/models/

# ✅ ГЛАВНОЕ ИЗМЕНЕНИЕ:
# Используем curl для надежного скачивания файлов по прямым ссылкам.
# Эти ссылки указывают на "сырые" файлы и не должны требовать авторизации.
RUN curl -L -o /app/models/config.json "https://huggingface.co/coqui/XTTS-v2/raw/main/config.json"
RUN curl -L -o /app/models/vocab.json "https://huggingface.co/coqui/XTTS-v2/raw/main/vocab.json"
# Для большого файла модели используем git lfs, самый надежный способ
RUN git clone https://huggingface.co/coqui/XTTS-v2 /temp_model_repo \
    && mv /temp_model_repo/model.pth /app/models/model.pth \
    && rm -rf /temp_model_repo

# Жестко указываем, какой программой запускаться.
ENTRYPOINT ["/usr/local/bin/tts-server"]

# Указываем прямые пути к файлам, которые мы только что скачали.
CMD [ \
    "--model_path", "/app/models/model.pth", \
    "--config_path", "/app/models/config.json", \
    "--vocoder_path", "/app/models/model.pth", \
    "--vocoder_config_path", "/app/models/config.json" \
]
