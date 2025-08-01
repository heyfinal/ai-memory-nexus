from setuptools import setup, find_packages

setup(
    name="memory_system",
    version="0.1.0",
    packages=find_packages(exclude=["tests"]),
    install_requires=[],
    entry_points={
        'console_scripts': [
            'memory-system=memory_system.cli:main',
        ],
    },
)
