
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

# Update the package list and install necessary dependencies for Helm
sudo apt-get update
sudo apt-get install curl gpg apt-transport-https --yes
curl -fsSL https://packages.buildkite.com/helm-linux/helm-debian/gpgkey | gpg --dearmor | sudo tee /usr/share/keyrings/helm.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/helm.gpg] https://packages.buildkite.com/helm-linux/helm-debian/any/ any main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list
sudo apt-get update
sudo apt-get install helm --yes

# Add the Cilium Helm repository and install Cilium
helm repo add cilium https://helm.cilium.io/
helm repo update

# Install Cilium CNI with Helm
helm install cilium cilium/cilium   --namespace kube-system   --set kubeProxyReplacement=true   --set cni.enabled=true   --set operator.enabled=true

