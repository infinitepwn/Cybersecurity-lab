// SPDX-License-Identifier: GPL-2.0
/* This module runs in the dedicated user VM, never in the WSL host kernel. */
#include <linux/init.h>
#include <linux/module.h>
#include <linux/ip.h>
#include <linux/inet.h>
#include <linux/netfilter.h>
#include <linux/netfilter_ipv4.h>
#include <net/net_namespace.h>

static bool block_icmp = true;
static bool block_ip = true;
static char *blocked_ip = "192.168.4.105";
static __be32 blocked_addr;
module_param(block_icmp, bool, 0444);
module_param(block_ip, bool, 0444);
module_param(blocked_ip, charp, 0444);
MODULE_PARM_DESC(blocked_ip, "Destination IPv4 address to block");

static unsigned int nf_blockicmppkt_handler(void *priv, struct sk_buff *skb,
                                          const struct nf_hook_state *state)
{
    const struct iphdr *iph;
    if (!skb || !block_icmp)
        return NF_ACCEPT;
    iph = ip_hdr(skb);
    if (iph && iph->protocol == IPPROTO_ICMP) {
        pr_info_ratelimited("exp5_netfilter: Drop ICMP packet to %pI4\n", &iph->daddr);
        return NF_DROP;
    }
    return NF_ACCEPT;
}

static unsigned int nf_blockipaddr_handler(void *priv, struct sk_buff *skb,
                                         const struct nf_hook_state *state)
{
    const struct iphdr *iph;
    if (!skb || !block_ip)
        return NF_ACCEPT;
    iph = ip_hdr(skb);
    /* LOCAL_OUT inspects the destination, matching the handout's stated goal. */
    if (iph && iph->daddr == blocked_addr) {
        pr_info_ratelimited("exp5_netfilter: Drop destination %pI4\n", &iph->daddr);
        return NF_DROP;
    }
    return NF_ACCEPT;
}

static struct nf_hook_ops hooks[] = {
    {
        .hook = nf_blockicmppkt_handler,
        .pf = NFPROTO_IPV4,
        .hooknum = NF_INET_LOCAL_OUT,
        .priority = NF_IP_PRI_FIRST,
    },
    {
        .hook = nf_blockipaddr_handler,
        .pf = NFPROTO_IPV4,
        .hooknum = NF_INET_LOCAL_OUT,
        .priority = NF_IP_PRI_FIRST + 1,
    },
};

static int __init lab_filter_init(void)
{
    int result;
    if (!in4_pton(blocked_ip, -1, (u8 *)&blocked_addr, -1, NULL))
        return -EINVAL;
    result = nf_register_net_hooks(&init_net, hooks, ARRAY_SIZE(hooks));
    if (!result)
        pr_info("exp5_netfilter: loaded icmp=%d ip=%d destination=%pI4\n",
                block_icmp, block_ip, &blocked_addr);
    return result;
}

static void __exit lab_filter_exit(void)
{
    nf_unregister_net_hooks(&init_net, hooks, ARRAY_SIZE(hooks));
    pr_info("exp5_netfilter: unloaded\n");
}

module_init(lab_filter_init);
module_exit(lab_filter_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Experiment 5 ICMP and destination IPv4 packet filter");
