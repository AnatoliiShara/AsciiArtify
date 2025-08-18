# kubectl-kubeplugin

A kubectl plugin to get Kubernetes resource usage statistics using the metrics API.

## Overview

This plugin provides an easy way to retrieve CPU and memory usage statistics for Kubernetes resources (pods and nodes) in a structured format.

## Installation

### Prerequisites
- `kubectl` installed and configured
- Kubernetes cluster with metrics-server running
- Bash shell

### Setup

1. **Download the plugin:**
   ```bash
   wget https://raw.githubusercontent.com/AnatoliiShara/AsciiArtify/main/scripts/kubectl-kubeplugin
   ```

2. **Make it executable:**
   ```bash
   chmod +x kubectl-kubeplugin
   ```

3. **Add to PATH:**
   ```bash
   sudo mv kubectl-kubeplugin /usr/local/bin/
   # OR add current directory to PATH
   export PATH=$PWD:$PATH
   ```

4. **Verify installation:**
   ```bash
   kubectl plugin list
   kubectl kubeplugin --help
   ```

## Usage

### Basic Syntax
```bash
kubectl kubeplugin <resource_type> [namespace]
```

### Examples

**Show node statistics (cluster-wide):**
```bash
kubectl kubeplugin node
```

**Show pod statistics in default namespace:**
```bash
kubectl kubeplugin pod
```

**Show pod statistics in specific namespace:**
```bash
kubectl kubeplugin pod kube-system
```

**Get help:**
```bash
kubectl kubeplugin --help
```

## Output Format

The plugin outputs data in CSV format:
```
Resource, Namespace, Name, CPU, Memory
```

### Example Output

**Node statistics:**
```
Resource, Namespace, Name, CPU, Memory
node, cluster-wide, k3d-asciiartify-agent-0, 46m, 177Mi
node, cluster-wide, k3d-asciiartify-server-0, 90m, 543Mi
```

**Pod statistics:**
```
Resource, Namespace, Name, CPU, Memory
pod, kube-system, coredns-ccb96694c-bdblk, 3m, 14Mi
pod, kube-system, local-path-provisioner-5cf85fd84d-r67v4, 1m, 7Mi
pod, kube-system, metrics-server-5985cbc9d7-mstk7, 6m, 20Mi
pod, kube-system, traefik-5d45fc8cc9-6s4ls, 1m, 28Mi
```

## Supported Resources

- **pod/pods** - Shows CPU and memory usage for pods
- **node/nodes** - Shows CPU and memory usage for cluster nodes

## ⚙️ Requirements

- **metrics-server**: The plugin requires metrics-server to be installed and running in your cluster
- **Permissions**: Requires read access to metrics API (`kubectl top` equivalent permissions)

### Checking metrics-server
```bash
kubectl top nodes
# Should return node resource usage without errors
```

## Troubleshooting

### Common Issues

**Error: "Metrics server is not available"**
- Ensure metrics-server is installed: `kubectl get pods -n kube-system | grep metrics-server`
- Install metrics-server if missing: `kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml`

**Error: "unknown command 'kubeplugin'"**
- Verify plugin is in PATH: `kubectl plugin list`
- Check file permissions: `ls -la kubectl-kubeplugin`
- Ensure file is executable: `chmod +x kubectl-kubeplugin`

**Error: "Unsupported resource type"**
- Only `pod` and `node` resource types are supported
- Use `kubectl kubeplugin --help` for valid options

## 🧪 Testing

Test the plugin with your cluster:

```bash
# Test node statistics
kubectl kubeplugin node

# Test pod statistics
kubectl kubeplugin pod kube-system

# Test help
kubectl kubeplugin --help

# Test error handling
kubectl kubeplugin invalid-resource
```

## Real Cluster Output Example

From AsciiArtify k3d cluster in kube-system namespace:

```
Resource, Namespace, Name, CPU, Memory
pod, kube-system, coredns-ccb96694c-bdblk, 3m, 14Mi
pod, kube-system, local-path-provisioner-5cf85fd84d-r67v4, 1m, 7Mi
pod, kube-system, metrics-server-5985cbc9d7-mstk7, 6m, 20Mi
pod, kube-system, svclb-traefik-034a043f-6j7kf, 0m, 0Mi
pod, kube-system, svclb-traefik-034a043f-lcb8r, 0m, 0Mi
pod, kube-system, traefik-5d45fc8cc9-6s4ls, 1m, 28Mi
```

## 🔍 Technical Details

### What was fixed from original script:
1. **Argument parsing**: Fixed incorrect `$0`, `$1`, `$2` usage
2. **Command structure**: Proper kubectl command formatting
3. **Error handling**: Added comprehensive validation and error messages
4. **Resource validation**: Added support for resource type validation
5. **Help system**: Added detailed help and usage information
6. **Output formatting**: Consistent CSV format output
7. **Namespace handling**: Proper namespace parameter handling

### Code structure:
- Input validation and help system
- Resource type validation (`pod` vs `node`)
- Metrics server availability check
- Proper kubectl command execution
- Formatted output with colors
- Error handling and user feedback

## Contributing

Feel free to submit issues and enhancement requests!

## License

This project is part of the AsciiArtify DevOps learning initiative.

---

**Author**: Anatolii Shara  
**Project**: AsciiArtify  
**Repository**: https://github.com/AnatoliiShara/AsciiArtify