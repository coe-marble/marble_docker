from pathlib import Path

from setuptools import setup

package_root = Path(__file__).parent / 'marble_docker'
assets = [
    str(path.relative_to(package_root))
    for folder in ('docker_base', 'ros_image')
    for path in sorted((package_root / folder).rglob('*'))
    if path.is_file()
]

setup(
    name='marble_docker',
    version='0.1.0',
    packages=['marble_docker'],
    package_data={'marble_docker': assets},
    include_package_data=True,
    zip_safe=False,
    python_requires='>=3.10',
    entry_points={
        'console_scripts': [
            'marble-docker-path=marble_docker.cli:main',
        ],
    },
    maintainer='mandicluka',
    maintainer_email='luka.mandic311@gmail.com',
    description='Docker build assets for Marble vehicles',
    license='Apache-2.0',
)
