ARG PYTHON_VERSION=3.14
FROM python:${PYTHON_VERSION}-alpine AS build

RUN apk add --no-cache git cmake make g++ openblas-dev

ARG LIB_VERSION=4.7.2
RUN git clone -b v${LIB_VERSION} --depth 1 --recursive https://github.com/OpenNMT/CTranslate2 /src

# https://github.com/OpenNMT/CTranslate2/blob/master/docs/installation.md#install-from-sources
RUN cmake -B /src/build -S /src \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_CLI=OFF \
    -DOPENMP_RUNTIME=COMP \
    -DWITH_MKL=OFF \
    -DWITH_OPENBLAS=ON \
    -DWITH_RUY=ON \
    -DCMAKE_INSTALL_PREFIX=/usr/local \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DCMAKE_CXX_FLAGS="-Dfstat64=fstat -Dstat64=stat"

RUN cmake --build /src/build -j$(nproc) && \
    cmake --install /src/build

RUN pip install pybind11 repairwheel && \
    cd /src/python && \
    pip install -r install_requirements.txt && \
    python setup.py bdist_wheel && \
    repairwheel dist/*.whl -o /dist

FROM scratch
COPY --from=build /dist /
