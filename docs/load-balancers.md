Load Balancer sit between the application frontend service and user.
User access the load balancer public dns hostname and it serves the frontend sitting inside the private subnet of k8s cluster.
Load balancer is inside public subnet inside vpc so it's accesible via internet gateway.
As public subnets have route to internet gateway so it can reach to load balancer.

The load balancer we have used is internet facing, another type is internal in which the load balancer is inside the private subnet and dns resolves only to private ips, so not reachable from internet.

In EKS we can use aws application load balancer using ingress controller provided by aws which runs as deployment inside the kube-system namespace. We use helm relesase to install it inside the cluster.

ingress resource -> defines the rules to reach the target services inside the cluster from load balancer

ALB controller requires service account which is accociated with eks pod identity that gives necessary permission (iam roles and policies) to ingress controller running inside the k8s cluster to watch ingress resource and create elastic load balancers in public subnet which connects the private cluster IP of service to dns host.

Load balancer routes the traffic to correct service and in production environment generally a load balancer is in multiple avalability zones, so if one fails it does not becomes a single point of failure it moves to the next LB.