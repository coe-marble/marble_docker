# syntax=docker/dockerfile:1

ARG ROS_DISTRO=lyrical
ARG IMAGE_TAG=ros-base

FROM ros:${ROS_DISTRO}-${IMAGE_TAG}

ARG ROS_DISTRO=lyrical
ARG USER=stdops
ARG USER_UID=1005
ARG USER_GID=${USER_UID}
ARG ROS_VERSION=2
ARG TMUX_CONFIG_PATH=""

ARG CONFIG_DIR=/opt/marble

# install commonly used packages
RUN apt-get -y update && apt-get install -y --no-install-recommends \
      whois \
      minicom \
      socat \
      byobu \
      vim \
      gpsd \
      bridge-utils \
      build-essential \
      git \
      cmake \
      tree \
      python3-pip \
      python3-venv \
      unzip \
      net-tools \
      iputils-ping\
      jq \
      ssh \
      supervisor \
      htop\
      openssh-server\
      tmux\
      ros-dev-tools

RUN if [ ${ROS_VERSION} = 2 ] ; then\
        apt-get -y update && apt-get -y install \
            ros-${ROS_DISTRO}-rmw-cyclonedds-cpp\
            j2cli; \
    else\
        apt-get -y update && apt-get -y install \
            python3-catkin-tools python3-osrf-pycommon; \
    fi

# install common python3 packages
RUN python3 -m venv --system-site-packages /opt/marble-venv \
  && /opt/marble-venv/bin/pip install --no-cache-dir \
    j2cli \
    yq
ENV PATH="/opt/marble-venv/bin:${PATH}"


# Load non-secret build files. Passwords are supplied through a BuildKit secret.
COPY ./files /extra_files

# SETUP USERS AND PASSWORDS

SHELL ["/bin/bash", "-c"]
# Setup root user
RUN --mount=type=secret,id=passwords,required=true \
    root_password="$(yq -r '.root_password' /run/secrets/passwords)" \
    && printf 'root:%s\n' "${root_password}" | chpasswd
RUN install -d -m 0700 /root/.ssh

# Setup user and add to sudoers
RUN groupadd -g ${USER_GID} ${USER} && useradd -u ${USER_UID} -g ${USER_GID} -ms /bin/bash ${USER} && adduser ${USER} sudo
RUN echo '%sudo ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

RUN --mount=type=secret,id=passwords,required=true \
    user_password="$(yq -r '.user_password' /run/secrets/passwords)" \
    && printf '%s:%s\n' "${USER}" "${user_password}" | chpasswd
RUN usermod -a -G sudo,dialout ${USER}

RUN chown -R ${USER}:${USER} /opt/marble-venv
USER ${USER}
WORKDIR /home/${USER}

# SETUP USER SSH
RUN install -d -m 0700 /home/${USER}/.ssh
RUN ssh-keyscan github.com >> ~/.ssh/known_hosts

RUN sudo mkdir -p ${CONFIG_DIR} -m 0700 \
    && sudo chown ${USER} ${CONFIG_DIR}\
    && mkdir -p ${CONFIG_DIR}/etc

# ADD SOURCING TO THE START OF THE BASHRC
# TO BE ABLE TO SOURCE ROS IN NON-INTERACTIVE BASH SCRIPTS
RUN echo "export CONFIG_DIR_ESCAPED=\"$(echo ${CONFIG_DIR} | sed 's/\//\\\//g')\"" >> /tmp/config_escaped_var\
    && . /tmp/config_escaped_var\
    && echo ${CONFIG_DIR_ESCAPED}\
    && sed -i "1s/^/\#### LOAD ENVIRONMENT VARIABLES ####\n\
export \$(test -f ~\/.env.d\/vehicle_env \&\& grep -v '^#' ~\/.env.d\/vehicle_env | xargs -d '\\\\n') \&> \/dev\/null\n\
export \$(test -f ~\/.env.d\/compose_env \&\& grep -v '^#' ~\/.env.d\/compose_env | xargs -d '\\\\n') \&> \/dev\/null\n\
source ${CONFIG_DIR_ESCAPED}\/etc\/docker_envfile \&> \/dev\/null\n\
source \/opt\/ros\/${ROS_DISTRO}\/setup.bash \&> \/dev\/null\n\
source \/usr\/share\/colcon_argcomplete\/hook\/colcon-argcomplete.bash \&> \/dev\/null\n\
source ${CONFIG_DIR_ESCAPED}\/ros_executables\/install\/setup.bash \&> \/dev\/null\n\
export PATH=\"\/opt\/marble-venv\/bin:\$PATH\"\n /" ~/.bashrc\
    && rm /tmp/config_escaped_var

# SET ENVIRONMENT VARIABLES
RUN sed -e 's/^/export \"/' -e 's/$/\" \&> \/dev\/null /' /extra_files/envs >> ${CONFIG_DIR}/etc/envfile_tmp
RUN echo -e "\nexport \"CONFIG_DIR=${CONFIG_DIR}\" &> /dev/null  " >> ${CONFIG_DIR}/etc/envfile_tmp

RUN echo "$(echo '#### START LABUST_BASE ENV SETUP ####';cat ${CONFIG_DIR}/etc/envfile_tmp; echo $'\n#### END LABUST_BASE ENV SETUP ####')" \
    >> ${CONFIG_DIR}/etc/docker_envfile

RUN if [ "${ROS_DISTRO}" = "humble" ]; then \
        sudo apt-get install -y python3-wstool; \
    elif sudo apt-cache show python3-vcstool 2>/dev/null | grep -q '^Package: python3-vcstool$'; then \
        sudo apt-get install -y python3-vcstool; \
    else \
        echo "python3-vcstool is unavailable for ${ROS_DISTRO}" >&2; \
        exit 1; \
    fi && sudo apt-get install -y  && rosdep update


# ROS 1
# DO NOTHING


# ROS 2

# SETUP WSTOOL AND ROSDEP
RUN sudo apt-get install -y \
     python3-colcon-common-extensions

RUN cp -r /extra_files/dds_cfg ${CONFIG_DIR}; \
    cp -r /extra_files/sh_common ${CONFIG_DIR};

# setup tmux
RUN if  [ -n "${TMUX_CONFIG_PATH}" ]; then\
    echo "Installing tmux config";\
    git clone ${TMUX_CONFIG_PATH} ${CONFIG_DIR}/etc/common_configs/;\
    # ls ${CONFIG_DIR}/common_configs;\
    mkdir -p ~/.config/tmux;\
    mv ${CONFIG_DIR}/etc/common_configs/tmux/tmux.conf ~/.config/tmux/tmux.conf;\
    git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm;\
    /bin/bash ~/.tmux/plugins/tpm/bin/install_plugins all;\
    cp -rf ${CONFIG_DIR}/etc/common_configs/tmux/plugins/* ~/.tmux/plugins;\
    echo -e "export TMUXIFIER=\$HOME/.tmux/plugins/tmuxifier\n\
eval '/bin/bash \$HOME/.tmux/plugins/tmuxifier/init.sh'\n\
export PATH=\$PATH:\$HOME/.tmux/plugins/tmuxifier/bin" >> ~/.bashrc;\
    fi

WORKDIR "/home/${USER}"

RUN sudo rm -rf /extra_files
RUN sudo rm -rf ${CONFIG_DIR}/etc/envfile_tmp
