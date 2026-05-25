FROM python:3.12-slim

RUN useradd -m -u 1000 ctf

WORKDIR /srv/app
COPY app.py /srv/app/app.py
COPY projects /srv/app/projects
COPY flag /flag

RUN chmod 444 /flag \
    && chown -R root:root /srv/app \
    && chmod -R a-w /srv/app \
    && mkdir -p /srv/app/state /srv/app/public \
    && chown -R ctf:ctf /srv/app/state /srv/app/public

USER ctf
EXPOSE 8080

CMD ["python", "/srv/app/app.py"]
