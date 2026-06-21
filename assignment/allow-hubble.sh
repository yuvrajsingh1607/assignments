SERVERS=(31.22.104.56 95.133.253.112 95.133.253.118 95.133.253.146 95.133.253.81 95.133.253.88)
for PEER in "${SERVERS[@]}"; do
  ufw allow from "$PEER" to any port 4244 proto tcp
done
ufw reload
echo "Hubble port 4244 allowed on $(hostname)"
