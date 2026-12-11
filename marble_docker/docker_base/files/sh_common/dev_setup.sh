#! /bin/bash
# check that stdops is owner of the mount folder

mount_path_owner="$(stat -c '%U' ${MOUNT_PATH})";
sudo chown $USER "/home/$USER/.env.d"
if [ ! $mount_path_owner = $USER ]; then
    sudo chown $USER ${MOUNT_PATH}
fi

if [ -d ${CONFIG_DIR}/ros_executables ]; then
    sudo rm -rf ${CONFIG_DIR}/ros_executables
fi


if [ -z $MOUNT_PATH ]; then
    echo "Variable 'MOUNT_PATH' must be set. Exiting..."
    exit 1
fi

if [ -z $METAPACKAGE_REPO_NAME ]; then
    echo "Variable 'METAPACKAGE_REPO_NAME' must be set. Exiting..."
    exit 1
fi

mkdir -p ${MOUNT_PATH}/ros2_ws/src
cd ${MOUNT_PATH}/ros2_ws/src


# currently in src
# clone or pull metapackage
is_new=0
if [ ! -d $METAPACKAGE_REPO_NAME ]; then
    if [ -z "$REMOTE_METAPACKAGE_CLONE_COMMAND" ]; then
        echo "Variable 'REMOTE_METAPACKAGE_CLONE_COMMAND' must be set. Exiting..."
	exit 1
    fi
    echo -e "Cloning the remote repository with command:\n    ${REMOTE_METAPACKAGE_CLONE_COMMAND}"
    $REMOTE_METAPACKAGE_CLONE_COMMAND
    is_new=1
else
    cd ${METAPACKAGE_REPO_NAME}

    echo "Pulling newest metapackage changes"
    git pull
    cd ..
fi

update_packages=${UPDATE_PACKAGES_ON_LAUNCH:-0}
if [ ! $UPDATE_PACKAGES_ON_LAUNCH = 0 ]; then
	if [[ $is_new == 1 ]]; then
		echo "Running wstool init command"
		rm -f .rosinstall # remove old .rosinstall file
		wstool init . ${METAPACKAGE_REPO_NAME}/dependencies.rosinstall
	else
		echo "Running wstool update command"
		wstool update
	fi
fi

# add mount sourcing to bashrc
LINE='source ${MOUNT_PATH}/ros2_ws/install/setup.bash &> /dev/null'
FILE=/home/${USER}/.bashrc
grep -qF -- "$LINE" "$FILE" || echo "$LINE" >> "$FILE"

echo "Dev container initialization completed successfully"

