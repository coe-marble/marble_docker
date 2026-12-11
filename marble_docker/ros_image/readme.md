# Vehicle dev image

This image receives outside context for the vehicle. To do this, call docker build the following way:

```
    docker build -f "$(marble-docker-path ros_image/Dockerfile)" \
      -t <image-name> --build-arg ROS_DISTRO=lyrical \
      --build-arg REPOSITORY_NAME=<vehicle-repository-name> <vehicle-build-context>
```

Build context has the following structure:
```

├── files
│   ├── preinstall
│   │   ├── apt_requirements.txt
│   │   ├── pip_requirements.txt
│   ├── postinstall
│   │   ├── envs
│   │   ├── startup_script.sh
│   │   ├── custom_substitutions.yaml
│   │   ├── ros_config
│   │   |    ├── <your-config-files>.yaml.j2

```

## Preinstall

The preinstall folder is copied to the image before ros package installation.

Here, the `apt_requirements.txt` are installed using apt install.
The `pip_requirements.txt` are installed using pip install.

## Postinstall

The preinstall folder is copied to the image after ros package installation.

Here, the `envs` file contains image-specific environment variables that override the vehicle variables
The `startup_script.sh` is the script that will be run when container is first run.

`ros_config` folder contains j2 templated files for ros configurations.

`custom_substitutions.yaml` allows you to specify custom keyworks that are resolved during container start.
You can use environment variables available in the docker container together with string literals

For example, if env variables have values `var1=test1` and `var2=test2`, the substitution `name1=text_${var1}_text_${var2}_text`
would resolve to: `text_test1_text_test2_text`. Resolved text would then be applied to the j2 template

List of available j2 template variables:
- ros_ns - resolved namespace of the vehicle

