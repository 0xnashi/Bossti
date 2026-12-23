FROM python:3.11

WORKDIR /ctf
COPY . /ctf

RUN pip install --no-cache-dir -r requirements.txt

EXPOSE 5000

# ctf.py's __main__ block binds Flask's default host 127.0.0.1 (loopback only),
# which is unreachable from outside the container. Serve the `app` object via
# `flask run` bound to 0.0.0.0 instead — this keeps the original challenge
# source (ctf.py) byte-for-byte unchanged.
ENV FLASK_APP=ctf.py
CMD ["flask", "run", "--host=0.0.0.0", "--port=5000"]
