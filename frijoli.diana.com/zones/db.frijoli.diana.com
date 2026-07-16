$TTL 86400
@   IN  SOA dns.frijoli.diana.com. charlesuwuc@gmail.com (
            5          ; Serial
            3600       ; Refresh
            1800       ; Retry
            604800     ; Expire
            86400 )    ; Minimum TTL

@       IN  NS      dns.frijoli.diana.com.
@       IN  NS      dns-quesitos.diana.com.


dns     IN  A       172.23.0.10
dns-quesitos.diana.com. IN  A       172.23.0.30

@       IN  A       172.23.0.10
www     IN  A       172.23.0.10
db      IN  A       172.23.0.20
