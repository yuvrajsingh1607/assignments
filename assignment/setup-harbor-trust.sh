mkdir -p /etc/containerd/certs.d/harbor.95.133.253.118.sslip.io

cat <<EOF > /etc/containerd/certs.d/harbor.95.133.253.118.sslip.io/hosts.toml
server = "https://harbor.95.133.253.118.sslip.io"

[host."https://harbor.95.133.253.118.sslip.io"]
  capabilities = ["pull", "resolve"]
  ca = "/etc/containerd/certs.d/harbor.95.133.253.118.sslip.io/ca.crt"
EOF

cat <<'CACERT' > /etc/containerd/certs.d/harbor.95.133.253.118.sslip.io/ca.crt
-----BEGIN CERTIFICATE-----
MIIBazCCARKgAwIBAgIUNW2F0Qhi4XSp4KcTtqevGlvWrHIwCgYIKoZIzj0EAwIw
FDESMBAGA1UEAxMJaGFyYm9yLWNhMB4XDTI2MDYyMDE2MTI1NVoXDTI2MDkxODE2
MTI1NVowFDESMBAGA1UEAxMJaGFyYm9yLWNhMFkwEwYHKoZIzj0CAQYIKoZIzj0D
AQcDQgAE/4fNJdIqD8Be2+66yNcKYcpiLaoaXr9SKKUGgiUH4pS8FXYTamJYV78T
7txidiNhVOVQI5iZ/rMdqkJ3HamapaNCMEAwDgYDVR0PAQH/BAQDAgKkMA8GA1Ud
EwEB/wQFMAMBAf8wHQYDVR0OBBYEFAIqy+tG2yXU5KD/KJShtM4pj0BeMAoGCCqG
SM49BAMCA0cAMEQCID3h+ZUyuiXywqTbS3USib7pa7f0ln5KcJ7i+gMb3hIzAiAX
AK2+r+INkJxq7rjw8A5wHaPMBR8aNDCU/bTOPBXFvQ==
-----END CERTIFICATE-----
CACERT

echo "Harbor CA trust configured on $(hostname)"
