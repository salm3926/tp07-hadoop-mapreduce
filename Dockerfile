FROM apache/hadoop:3.4.1

USER root

RUN curl -fL --retry 3 \
    https://repo.anaconda.com/miniconda/Miniconda3-py311_23.10.0-1-Linux-x86_64.sh \
    -o /tmp/miniconda.sh \
    && bash /tmp/miniconda.sh -b -p /opt/miniconda \
    && rm -f /tmp/miniconda.sh \
    && /opt/miniconda/bin/conda clean -afy

ENV PATH="/opt/miniconda/bin:${PATH}"

RUN python3 --version

USER hadoop
