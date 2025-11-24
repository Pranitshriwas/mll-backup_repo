#!/bin/bash
set -ex

# register cluster for Amazon Linux 2 ECS optimized AMI
echo "ECS_CLUSTER=${ecs_cluster_name}" >> /etc/ecs/ecs.config
echo "ECS_AVAILABLE_LOGGING_DRIVERS=[\"json-file\",\"awslogs\"]" >> /etc/ecs/ecs.config
echo "ECS_ENABLE_CONTAINER_METADATA=true" >> /etc/ecs/ecs.config

# ensure docker is up (AMZN2/ecs-optimized normally has it)
systemctl enable docker || true
systemctl start docker || true

# start/restart the amazon-ecs-init which will manage the agent container
/usr/libexec/amazon-ecs-init pre-start || true
sleep 5
/usr/libexec/amazon-ecs-init start || true