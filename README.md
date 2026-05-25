This project demonstrates the implementation of a highly available Azure web architecture using:

Azure Front Door
Multiple App Services
Multi-region deployment
Load balancing
HTTPS routing
Terraform Infrastructure as Code (IaC)

The goal of this lab was to simulate a production-style global web application architecture capable of handling regional failures while improving performance and availability.

Architecture
Regions Used
Region	Purpose
Central US (CUS)	Primary Web Application
North Central US (NCUS)	Secondary Web Application

---------------
Main Components
---------------

Azure Front Door
Azure Front Door acts as:

the global entry point,
the reverse proxy,
the load balancer,
and the traffic routing service.

The public endpoint created:

https://paulapp-lab.azurefd.net
App Services

Two Linux App Services were deployed:

App Service	Region
paulapp-cus-lab	Central US
paulapp-ncus-lab	North Central US

Both applications host the same website to provide High Availability (HA).

Origin Group

The Origin Group acts as the backend pool for Front Door.

It contains:

App Service CUS
App Service NCUS

This allows Azure Front Door to:

distribute traffic,
monitor backend health,
and fail over automatically.
High Availability Design
Active-Active Architecture

Both App Services were configured with:

priority = 1
weight   = 1000

This creates an Active-Active architecture where traffic can be distributed between both regions.

Failover

If one App Service becomes unavailable:

Azure Front Door automatically redirects traffic to the healthy backend.

This improves:

availability,
resiliency,
and user experience
