

# Infrastructure Provisioning using Terraform :

Below listed Infra is needed :
   1. EC2 Instances - 3 Nos.
   2. Security Groups to allow communication between Kubernetes Cluster Components.

### EC2 Instances :

   * 1 No. for Control Plane - atleast 2 vCPUs.
   * 2 Nos. for Data Plane

### Security Groups :

Reference : https://kubernetes.io/docs/reference/networking/ports-and-protocols/

In an environment with strict network boundaries, such as on-premises datacenter with physical network firewalls or Virtual Networks in Public Cloud, below Ports and Protocols should be kept open:

For Control Plane : 

| Protocol | Direction | Port Range | Purpose | Used By |
| -------- | -------- | -------- | -------- | -------- |
| TCP | Inbound | 6443 | Kubernetes API server | All |
| TCP | Inbound | 2379-2380 | etcd server client API | kube-apiserver, etcd |
| TCP | Inbound | 10250 | Kubelet API | Self, Control plane |
| TCP | Inbound | 10259 | kube-scheduler | Self |
| TCP | Inbound | 10257 | kube-controller-manager | Self |

For Data Plane :

| Protocol | Direction | Port Range | Purpose | Used By |
| -------- | -------- | -------- | -------- | -------- |
| TCP | Inbound | 10250 | Kubelet API | Self, Control plane |
| TCP | Inbound | 10256 | kube-proxy | Self, Load balancers |
| TCP | Inbound | 30000-32767 | NodePort Services† | All |
| UDP | Inbound | 30000-32767 | NodePort Services† | All |

### Set-up Kubernetes Cluster using bash script - Calico CNI :

   1. Execute the bash script on all 3 Nodes to configure prerequisites of Kubernetes Cluster. [ Script : bash_script_for_node_config.sh ]
   2. Initialize the Control Plane (on Control Node Only) ```sudo kubeadm init --pod-network-cidr=192.168.0.0/16```
   3. Note the output of Step 2. needed for configuring the Control Node and Joining the Worker Nodes.
   4. Install the CNI on Control Node ```kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.31.1/manifests/calico.yaml```
   5. Joining the Worker Nodes should be executed as a Root User. ```sudo kubeadm join <control-plane-internal-ip>:6443 --token <token> --discovery-token-ca-cert-hash sha256:<hash>```
   6. Check Cluster Node Status ```kubectl get nodes```
   7. Check Cluster Components Health ```kubectl get pods -A```
   8. Run a Test Deployment to Confirm Functionality ```kubectl create deployment nginx --image=nginx```

### Set-up Kubernetes Cluster using bash script - Cilium CNI :

   1. Execute the bash script on all 3 Nodes to configure prerequisites of Kubernetes Cluster. [ Script : bash_script_for_node_config.sh ]
   2. Initialize the Control Plane (on Control Node Only) ```sudo kubeadm init --pod-network-cidr=192.168.0.0/16```
   3. Note the output of Step 2. needed for configuring the Control Node and Joining the Worker Nodes.
   4. Update GPG Key to install Helm
      ```
      curl -fsSL https://packages.buildkite.com/helm-linux/helm-debian/gpgkey | gpg --dearmor | sudo tee /usr/share/keyrings/helm.gpg > /dev/null
      echo "deb [signed-by=/usr/share/keyrings/helm.gpg] https://packages.buildkite.com/helm-linux/helm-debian/any/ any main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list
      ```
   5. Install Helm ```sudo apt-get install helm --y```
   6. Add Helm Repository for Cilium
      ```
      helm repo add cilium https://helm.cilium.io/
      helm repo update
      ```
   7. Install Cilium CNI ```helm install cilium cilium/cilium   --namespace kube-system   --set kubeProxyReplacement=true   --set cni.enabled=true   --set operator.enabled=true```
   8. Joining the Worker Nodes should be executed as a Root User. ```sudo kubeadm join <control-plane-internal-ip>:6443 --token <token> --discovery-token-ca-cert-hash sha256:<hash>```
   9. Check Cluster Node Status ```kubectl get nodes```
   10. Check Cluster Components Health ```kubectl get pods -A```

### Create a Test Deployment & verify a working Kubernetes Cluster :

   1. SSH into Control Plane & apply the Nginx Deployment : ```kubectl apply -f nginx_deployment.yaml```
   2. SSH into Control Plane & apply the Nginx NodePort Service : ```kubectl apply -f nginx_nodeport_service.yaml```
   3. Verify pods are running (wait until STATUS is Running) : ```kubectl get pods -l app=nginx```
   4. Verify the service is mapped to port 30080 : ```kubectl get svc nginx-service```
   5. Configure EC2 Security Group on Worker Nodes. AWS Console --> Security Group --> Inbound Rules --> Add a Custom TCP rule for ```port 30080 from 0.0.0.0/0``` (or your specific IP)
   6. Test in the browser. Visit ```http://<OUR-EC2-PUBLIC-IP>:30080``` (or run ```curl http://localhost:30080``` directly from the EC2 terminal) to see the default "Welcome to nginx!" page.

### Few more Commands to test Deployment on Kubernetes Cluster :

   1. Scale up. ```kubectl scale deployment nginx-demo --replicas=4```
   2. Test self-healing. ```kubectl delete pod <pod-name>``` (run kubectl get pods immediately after to watch Kubernetes recreate it automatically)
   3. Clean up. ```kubectl delete -f nginx_deployment.yaml``` & ```kubectl apply -f nginx_nodeport_service.yaml```

