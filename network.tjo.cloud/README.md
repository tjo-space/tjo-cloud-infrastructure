# `network.tjo.cloud`

Handling networking between nodes and between virtual machines.

# Architecture

<img align="left" src="docs/network.excalidraw.svg" width="40%">

### Wireguard Network
This network is used to connect local networks together as well as attaching any external (Hetzner Cloud etc.)
virtual machine to the network.

All devices here use static IPv6 addresses.

### Local Network
This are L2 IPv6 networks for specific Proxmox Host. Reason to have this is so that all VM's on that
host have _next hop_ as the local router. Which can then do DNS, NTP, BGP and further routing.

# Subnets

- network.tjo.cloud where `fd74:6a6f:3030:/48` and `2a01:4f8:120:7700::/56` subnets are used.
- [k8s.tjo.cloud](../k8s.tjo.cloud/README.md) where the `fd6a:c03e:24d3::/48` subnet are being used.

## network.tjo.cloud

### Internal and Public Subnets

| Node               | Internal               | Public                 | Extension              |
|--------------------|------------------------|------------------------|------------------------|
| nevaroo host       | #                      | 2a01:4f8:120:7700::64  | #                      |
| #                  | #                      | #                      | #                      |
| nevaroo            | fd74:6a6f:3030:10::/64 | 2a01:4f8:120:7710::/64 | #                      |
| endor              | fd74:6a6f:3030:11::/64 | 2a01:4f8:120:7711::/64 | fd74:6a6f:3030:e1::/64 |
| batuu              | fd74:6a6f:3030:12::/64 | 2a01:4f8:120:7712::/64 | fd74:6a6f:3030:e1::/64 |
| jakku              | fd74:6a6f:3030:13::/64 | 2a01:4f8:120:7713::/64 | fd74:6a6f:3030:e1::/64 |
| kenari             | fd74:6a6f:3030:14::/64 | 2a01:4f8:120:7714::/64 | fd74:6a6f:3030:e2::/64 |
| #                  | #                      | #                      | #                      |
| Network Router VIP | fd74:6a6f:3030:53::/64 | #                      | #                      |
| #                  | #                      | #                      | #                      |
| Wireguard          | fd74:6a6f:3030:70::/64 | #                      | #                      |

__Internal__ is ULA prefix used for all the vms on the Node.

__Public__ is the GLA prefix used for all the vms on the Node.

__Extension__ is the ULA used for other machines on the same L2 network as Node. We use this to give other machines on the L2 (someone's home) access to the Internal network. The Public is still routed via the regular public internet.

The `nevaroo` node is special gateway node. This once routes traffic out to the internet
and it has the public `/56` routed to it. We use addresses from first /64 for the host itself (proxmox and router vm).

### Wireguard and BGP

| Node                                 | ID | IPv6                      | ASN   |
|--------------------------------------|----|---------------------------|-------|
| #                                    | #  | #                         | 65000 |
| nevaroo.network.tjo.cloud            | 10 | fd74:6a6f:3030:70::10/128 | 65010 |
| endor.network.tjo.cloud              | 11 | fd74:6a6f:3030:70::11/128 | 65011 |
| batuu.network.tjo.cloud              | 12 | fd74:6a6f:3030:70::12/128 | 65012 |
| jakku.network.tjo.cloud              | 13 | fd74:6a6f:3030:70::13/128 | 65013 |
| kenari.network.tjo.cloud             | 14 | fd74:6a6f:3030:70::14/128 | 65014 |
| #                                    | #  | #                         | #     |
| blue-hetzner-cloud.ingress.tjo.cloud | 21 | fd74:6a6f:3030:70::21/128 | 65021 |
| purple-hetzner-cloud.mail.tjo.cloud  | 22 | fd74:6a6f:3030:70::22/128 | 65022 |
