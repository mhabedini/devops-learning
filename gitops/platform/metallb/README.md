# MetalLB Configuration for Local Development

This directory contains MetalLB configurations for providing LoadBalancer services in local Kubernetes clusters.

## Overview

MetalLB is a load-balancer implementation for bare metal Kubernetes clusters, using standard routing protocols. It provides external IP addresses for services of type LoadBalancer.

## Components

- **MetalLB Application**: ArgoCD application for deploying MetalLB
- **IP Address Pool**: Configuration for IP address assignment
- **L2 Advertisement**: Layer 2 advertisement configuration

## Configuration

### IP Address Pool
- **Pool Name**: `production-public-ips`
- **IP Range**: `192.168.1.240-192.168.1.250`
- **Auto Assign**: Enabled
- **Purpose**: Provides IP addresses for LoadBalancer services

### L2 Advertisement
- **Protocol**: Layer 2 (ARP/NDP)
- **Interfaces**: `eth0`, `ens33`, `ens192`
- **Node Selector**: Linux nodes only

## Usage

### Deploy MetalLB
```bash
kubectl apply -f application.yaml
```

### Configure IP pools and advertisements
```bash
kubectl apply -f config.yaml
```

### Verify deployment
```bash
kubectl get pods -n metallb-system
kubectl get ipaddresspools -n metallb-system
kubectl get l2advertisements -n metallb-system
```

## Testing

### Create a test service
```bash
kubectl apply -f - <<EOF
apiVersion: v1
kind: Service
metadata:
  name: test-loadbalancer
  namespace: default
spec:
  type: LoadBalancer
  ports:
  - port: 80
    targetPort: 8080
  selector:
    app: test-app
EOF
```

### Check assigned IP
```bash
kubectl get service test-loadbalancer
```

### Test connectivity
```bash
# Get the assigned IP
IP=$(kubectl get service test-loadbalancer -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
echo "Testing connectivity to $IP"
curl http://$IP
```

## Integration

### With NGINX Ingress Controller
MetalLB provides external IP for NGINX Ingress Controller:
```yaml
service:
  type: LoadBalancer
  annotations:
    metallb.universe.tf/loadBalancerIPs: "192.168.1.240-192.168.1.250"
    metallb.universe.tf/address-pool: "production-public-ips"
```

### With External DNS
MetalLB can work with external-dns for automatic DNS registration:
```yaml
annotations:
  external-dns.alpha.kubernetes.io/hostname: my-app.example.com
  metallb.universe.tf/address-pool: "production-public-ips"
```

## Troubleshooting

### Check MetalLB logs
```bash
kubectl logs -n metallb-system deployment/controller
kubectl logs -n metallb-system daemonset/speaker
```

### Verify IP pool status
```bash
kubectl describe ipaddresspool production-public-ips -n metallb-system
```

### Check service events
```bash
kubectl describe service <service-name>
```

### Common Issues

1. **No IP assigned**: Check IP pool configuration and available IPs
2. **ARP conflicts**: Ensure IP range doesn't conflict with existing network
3. **Speaker not running**: Check node labels and tolerations
4. **Connectivity issues**: Verify firewall rules and network policies

## Network Requirements

### IP Address Planning
- Reserve a range of IP addresses for MetalLB
- Ensure IPs are not used by other devices on the network
- Consider network segmentation for isolation

### Firewall Rules
- Allow ARP traffic for Layer 2 mode
- Ensure no firewall blocking between nodes
- Check router/switch configurations

## Security Considerations

### IP Range Isolation
- Use dedicated IP ranges for MetalLB
- Implement network policies for service isolation
- Monitor IP usage and allocation

### Access Control
- Restrict access to MetalLB configuration
- Use RBAC for MetalLB resources
- Monitor MetalLB controller and speaker logs

## Advanced Configuration

### BGP Mode (for production)
For production environments, consider BGP mode:
```yaml
apiVersion: metallb.io/v1beta2
kind: BGPAdvertisement
metadata:
  name: bgp-advertisement
  namespace: metallb-system
spec:
  ipAddressPools:
  - production-public-ips
  peers:
  - bgp-peer-1
```

### Multiple IP Pools
Create multiple pools for different services:
```yaml
apiVersion: metallb.io/v1beta1
kind: IPAddressPool
metadata:
  name: development-ips
  namespace: metallb-system
spec:
  addresses:
  - 192.168.1.200-192.168.1.210
  autoAssign: false
```