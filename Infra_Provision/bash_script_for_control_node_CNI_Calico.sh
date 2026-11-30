
#!/bin/bash
echo "Script to Control Node Configuration with CNI Cilium"

# Initialize the Control Plane (on Control Node Only)
# The --pod-network-cidr flag configures the cluster for the CNI plugin
# 192.168.0.0/16 works for most setups (e.g., Calico, Cilium).
sudo kubeadm init --pod-network-cidr=192.168.0.0/16

# Set up kubeconfig for the current user
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

# Install Calico CNI
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.31.1/manifests/calico.yaml

