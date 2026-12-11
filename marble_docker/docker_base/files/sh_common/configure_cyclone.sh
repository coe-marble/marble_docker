#! /bin/bash

export RMW_IMPLEMENTATION=rmw_cyclonedds_cpp
sudo sysctl net.ipv4.ipfrag_time=3
sudo sysctl net.ipv4.ipfrag_high_thresh=134217728     # (128 MB)
sudo sysctl -w net.core.rmem_max=2147483647
export CYCLONEDDS_URI=${CONFIG_DIR}/dds_cfg/cyclone/cyclone_cfg.xml
