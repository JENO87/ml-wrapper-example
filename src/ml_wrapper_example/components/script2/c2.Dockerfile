FROM ml-wrapper-base:test
WORKDIR /app
RUN mkdir -p /scripts && curl -L https://raw.githubusercontent.com/JENO87/mock-script-repo/main/scripts/script2.py -o /scripts/script2.py
CMD ["python", "/scripts/script2.py"]
