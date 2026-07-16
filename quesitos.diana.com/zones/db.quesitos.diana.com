$TTL 86400
@   IN  SOA dns.quesitos.diana.com. charlesuwuc (
            4          ; Serial
            3600       ; Refresh
            1800       ; Retry
            604800     ; Expire
            86400 )    ; Minimum TTL

@       IN  NS      dns.quesitos.diana.com.
@       IN  NS      dns-frijoli.diana.com.


dns     IN  A       172.23.0.30
dns-frijoli.diana.com.  IN  A       172.23.0.10

@       IN  A       172.23.0.30
www     IN  A       172.23.0.30
db      IN  A       172.23.0.40
