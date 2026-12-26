ACM is Amazon certification manger.
It provides necessary certificates needed to make a secure HTTPS connection with SSL/TLS termination.
It is a tool that provision, stores, renews, and deploy public and private SSL/TLS certificates for single, multiple or wildcard domains.

DNS validation is required for our wildcard domains.

SSL/TLS certificates are digital identity card that proves that website is really who claims it to be.
SSL/TLS are security protocols that encrypts the user data before sending to server so that the information travel through public network cannot be readable by others and only server actually knows the private key to decrypt the data.

Why are certificates used?
Encryption only locks the data between user and server. But it does not claims that the person is same authority who user can trust.
Trusted companies called certificate authority who checks that website owner geneuinely control the web address before handling them a certificate.


What we have done?
We are using existing cloudflare dns service to avoid route53 management costs. But we need acm certificate to give a proove that our load balancer public dns hostname is secured.

We have used Cloudflare terraform provider to create dynamic dns records like primary CNAME record to route the traffic from domain name (shop.kineticworkflows.co) to our load balancer.

