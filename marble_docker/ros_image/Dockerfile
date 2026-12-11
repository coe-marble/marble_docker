# syntax=docker/dockerfile:1
ARG ROS_DISTRO=humble
ARG UBUNTU_VERSION=jammy

ARG BASE_NAME=marble-docker-base-${ROS_DISTRO}
ARG DOCKER_REGISTRY=ghcr.io/coe-marble
ARG IMAGE_TAG=latest
ARG USER=stdops


FROM $DOCKER_REGISTRY/$BASE_NAME:$IMAGE_TAG AS build_img

ARG REPOSITORY_NAME
ARG USER=stdops
ARG USER_UID=1005
ARG USER_GID=1005
ARG GIT_URI=git@github.com
ARG ORGANIZATION_NAME=coe-marble
ARG ROS_DISTRO=humble
ARG WORKDIR_FOLDER="marble"
ARG CLONE_REPO_ARGS=""
ARG VCS_IMPORT_ARGS=""
ARG PRE_BUILD_AFTER_DEPENDENCIES=false
ARG ROSDEP_SOURCE_PATHS="./src"
ARG COLCON_BUILD_ARGS=""
USER ${USER}

ENV REMOTE_METAPACKAGE_CLONE_COMMAND="git clone ${GIT_URI}:${ORGANIZATION_NAME}/${REPOSITORY_NAME}.git  ${CLONE_REPO_ARGS}"
ENV METAPACKAGE_REPO_NAME=${REPOSITORY_NAME}
ENV WORKSPACE_PATH="/opt/${WORKDIR_FOLDER}/ros_executables"


COPY ./files/preinstall /extra_files

# install common apt packages
RUN sudo apt-get update && sed 's/#.*//' /extra_files/apt_requirements.txt | xargs sudo apt-get install -y


WORKDIR "/home/${USER}"

RUN sudo mkdir -p /opt/${WORKDIR_FOLDER}/runtime\
    && sudo chown ${USER} /opt/${WORKDIR_FOLDER}/runtime\
    && sudo mkdir -p /opt/${WORKDIR_FOLDER}/third_party\
    && sudo chown ${USER} /opt/${WORKDIR_FOLDER}/third_party


RUN sudo mkdir -p ${WORKSPACE_PATH} \
    && sudo chown ${USER} ${WORKSPACE_PATH}\
    && mkdir ${WORKSPACE_PATH}/src

# Configure public host keys without persisting a private key.
RUN install -d -m 0700 ~/.ssh \
    && ssh-keyscan github.com >> ~/.ssh/known_hosts \
    && ssh-keyscan bitbucket.org >> ~/.ssh/known_hosts

WORKDIR "${WORKSPACE_PATH}/src"
RUN --mount=type=ssh,required=true,uid=${USER_UID},gid=${USER_GID},mode=0600 \
    $REMOTE_METAPACKAGE_CLONE_COMMAND \
    && read -r -a vcs_import_args <<< "${VCS_IMPORT_ARGS}" \
    && if test -f /extra_files/dependencies.repos; then \
        vcs import "${vcs_import_args[@]}" . < /extra_files/dependencies.repos; \
    elif test -f /extra_files/dependencies.rosinstall; then \
        wstool init . /extra_files/dependencies.rosinstall; \
    elif test -f "./${REPOSITORY_NAME}/dependencies.repos"; then \
        vcs import "${vcs_import_args[@]}" . < "./${REPOSITORY_NAME}/dependencies.repos"; \
    elif test -f "./${REPOSITORY_NAME}/dependencies.rosinstall"; then \
        wstool init . "./${REPOSITORY_NAME}/dependencies.rosinstall"; \
    fi
RUN --mount=type=ssh,required=true,uid=${USER_UID},gid=${USER_GID},mode=0600 \
    if test -f /extra_files/pre_build.sh; then \
    cp /extra_files/pre_build.sh /opt/${WORKDIR_FOLDER}/runtime/pre_build.sh \
    && chmod u+x /opt/${WORKDIR_FOLDER}/runtime/pre_build.sh\
    && if [ "${PRE_BUILD_AFTER_DEPENDENCIES}" != "true" ]; then \
        source /opt/${WORKDIR_FOLDER}/runtime/pre_build.sh; \
    fi; fi


# install deps and build

WORKDIR "${WORKSPACE_PATH}"

RUN read -r -a rosdep_source_paths <<< "${ROSDEP_SOURCE_PATHS}" \
    && sudo touch install_dependencies.sh \
    && sudo chown ${USER}:${USER} install_dependencies.sh \
    && echo "#!/bin/bash" > install_dependencies.sh \
    && chmod +x ./install_dependencies.sh \
    && { [ ! -f "${WORKSPACE_PATH}/install/setup.sh" ] || . "${WORKSPACE_PATH}/install/setup.sh" || true; } \
    && sudo -E rosdep install -y -s --from-paths "${rosdep_source_paths[@]}" --ignore-src \
        --rosdistro "${ROS_DISTRO}" --skip-keys="$(</extra_files/build_skip_keys)" \
        >> install_dependencies.sh \
    && sed -i 's/-y/& --no-install-recommends/' install_dependencies.sh


RUN read -r -a rosdep_source_paths <<< "${ROSDEP_SOURCE_PATHS}" \
    && { [ ! -f "${WORKSPACE_PATH}/install/setup.sh" ] || . "${WORKSPACE_PATH}/install/setup.sh" || true; } \
    && sudo -E rosdep install -y --from-paths "${rosdep_source_paths[@]}" --ignore-src \
        --rosdistro "${ROS_DISTRO}" --skip-keys="$(</extra_files/build_skip_keys)"

# RPP bootstrap needs native dependencies before it can generate interfaces.
# Keep the earlier hook order for existing vehicle profiles.
RUN --mount=type=ssh,required=true,uid=${USER_UID},gid=${USER_GID},mode=0600 \
    if [ "${PRE_BUILD_AFTER_DEPENDENCIES}" = "true" ] \
        && [ -f /opt/${WORKDIR_FOLDER}/runtime/pre_build.sh ]; then \
        source /opt/${WORKDIR_FOLDER}/runtime/pre_build.sh; \
    fi
RUN source /opt/ros/${ROS_DISTRO}/setup.bash \
    && { [ ! -f "${WORKSPACE_PATH}/install/setup.sh" ] || . "${WORKSPACE_PATH}/install/setup.sh" || true; } \
    && if [ "${ROS_DISTRO}" = "noetic" ]; then catkin build && cp -Lr devel install; \
       else read -r -a colcon_build_args <<< "${COLCON_BUILD_ARGS}" \
         && python3 "$(command -v colcon)" build --parallel-workers 2 "${colcon_build_args[@]}"; fi

# add image env variables to environment file
RUN echo -e "REMOTE_METAPACKAGE_CLONE_COMMAND=\"${REMOTE_METAPACKAGE_CLONE_COMMAND}\"\n\
METAPACKAGE_REPO_NAME=\"${METAPACKAGE_REPO_NAME}\""\
| sudo tee -a /repository_envs



# FINAL RESULT IMAGE

FROM $DOCKER_REGISTRY/$BASE_NAME:$IMAGE_TAG AS result_img

ARG USER=stdops
ARG VAR_NAMESPACE=""
ARG IMAGE_DISPLAY_INFO=MARBLE_IMG
ARG WORKDIR_FOLDER="marble"

ENV WORKSPACE_PATH="/opt/${WORKDIR_FOLDER}/ros_executables"

COPY ./files/preinstall /extra_files


# install common apt packages
RUN sudo apt-get update && sed 's/#.*//' /extra_files/apt_requirements.txt | xargs sudo apt-get install -y

# install common python3 packages
RUN sudo /opt/marble-venv/bin/pip install --no-cache-dir \
    -r /extra_files/pip_requirements.txt

# install rosdependencies
COPY --from=build_img ${WORKSPACE_PATH}/install_dependencies.sh /opt/${WORKDIR_FOLDER}/etc/install_dependencies.sh

RUN sudo /opt/${WORKDIR_FOLDER}/etc/install_dependencies.sh

# copy build and install files
# COPY --from=build_img /opt/${WORKDIR_FOLDER}/ros_executables/install /opt/${WORKDIR_FOLDER}/ros_executables/install
COPY --from=build_img ${WORKSPACE_PATH} ${WORKSPACE_PATH}

COPY ./files/postinstall /extra_files

WORKDIR "/home/${USER}"

COPY --from=build_img /repository_envs temp_envs

# SET ENVIRONMENT VARIABLES
RUN  sed -e 's/^/export /' -e 's/$/ \&> \/dev\/null /' temp_envs >> /opt/${WORKDIR_FOLDER}/etc/envfile_tmp\
    && sed -e 's/^/export /' -e 's/$/ \&> \/dev\/null /' /extra_files/envs >> /opt/${WORKDIR_FOLDER}/etc/envfile_tmp\
    && if [ ! -z ${VAR_NAMESPACE} ] ; then echo -e "\nexport VAR_NAMESPACE=${VAR_NAMESPACE}" >> /opt/${WORKDIR_FOLDER}/etc/envfile_tmp;  fi\
    && rm temp_envs

RUN echo -e "\n\n#### START ${IMAGE_DISPLAY_INFO} ENV SETUP ####\n" >> /opt/${WORKDIR_FOLDER}/etc/docker_envfile \
    && cat /opt/${WORKDIR_FOLDER}/etc/envfile_tmp >> /opt/${WORKDIR_FOLDER}/etc/docker_envfile \
    && echo -e "\n#### END ${IMAGE_DISPLAY_INFO} ENV SETUP ####" >> /opt/${WORKDIR_FOLDER}/etc/docker_envfile



COPY --from=build_img /opt/${WORKDIR_FOLDER}/third_party /opt/${WORKDIR_FOLDER}/third_party
# Copy and setup startup script
RUN mkdir -p /opt/${WORKDIR_FOLDER}/runtime\
    && cp /extra_files/startup_script.sh /opt/${WORKDIR_FOLDER}/runtime/startup_script.sh \
    && chmod u+x /opt/${WORKDIR_FOLDER}/runtime/startup_script.sh; \
    (if test -f /extra_files/post_build.sh; then \
        cp /extra_files/post_build.sh /opt/${WORKDIR_FOLDER}/runtime/post_build.sh \
        && chmod u+x /opt/${WORKDIR_FOLDER}/runtime/post_build.sh\
        && /opt/${WORKDIR_FOLDER}/runtime/post_build.sh; fi)


# Create the main startup script. It is always the image entrypoint; after
# shared setup it decides whether this is a dev container or a normal runtime.
RUN printf '%s\n' \
    '#!/usr/bin/env bash' \
    'source ~/.bashrc' \
    '' \
    'set -euo pipefail' \
    '' \
    'if [[ "${START_SSH_SERVER_ON_START:-0}" != "0" ]]; then' \
    "    /opt/${WORKDIR_FOLDER}/sh_common/run_ssh_server.sh" \
    'fi' \
    '' \
    'if [[ "${IS_DEV_CONTAINER:-0}" != "0" ]]; then' \
    "    source /opt/${WORKDIR_FOLDER}/sh_common/dev_setup.sh" \
    '    exec /usr/bin/tail -f /dev/null' \
    'fi' \
    '' \
    'if [[ -n "${ENTRYPOINT_OVERRIDE:-}" ]]; then' \
    '    exec ${ENTRYPOINT_OVERRIDE}' \
    'fi' \
    '' \
    "exec /opt/${WORKDIR_FOLDER}/runtime/startup_script.sh" \
    > /opt/${WORKDIR_FOLDER}/runtime/startup_script_main.sh \
    && chmod u+x /opt/${WORKDIR_FOLDER}/runtime/startup_script_main.sh



WORKDIR "/home/${USER}"
ENTRYPOINT /opt/${WORKDIR_FOLDER}/runtime/startup_script_main.sh

RUN sudo rm -rf /extra_files
RUN sudo rm -rf /opt/${WORKDIR_FOLDER}/etc/envfile_tmp
