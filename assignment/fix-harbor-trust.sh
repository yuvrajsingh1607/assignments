mkdir -p /etc/containerd/certs.d/harbor.95.133.253.118.sslip.io
cp /etc/containerd/certs.d/harbor.95.133.253.118.sslip.io/ca.crt /usr/local/share/ca-certificates/harbor-ca.crt
update-ca-certificates
systemctl restart containerd
echo "System CA trust fixed on $(hostname)"
