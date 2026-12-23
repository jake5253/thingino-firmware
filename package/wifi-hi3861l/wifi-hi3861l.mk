################################################################################
#
# wifi-hi3861l: HiSilicon Hi3861L SDIO Wi-Fi, hichannel host driver
#
# The Hi3861L runs its own Wi-Fi stack from its own flash. The T31 side is the
# hichannel driver (hichannel.ko: SDIO transport, netlink protocol 28, wlan0)
# plus userland: hi3861d keeps the link alive and hands over the credentials,
# hi3861-net applies the chip's IP lease to wlan0, hi3861-reboot makes every
# reboot go through the Hi3861L.
# Driver source: the hichannel port in the thingino-hi3861 repo. For local
# work, point WIFI_HI3861L_OVERRIDE_SRCDIR at a checkout in user/.../local.mk.
#
################################################################################

WIFI_HI3861L_SITE_METHOD = git
WIFI_HI3861L_SITE = https://github.com/jake5253/thingino-hi3861
WIFI_HI3861L_SITE_BRANCH = main
WIFI_HI3861L_VERSION = 51a2f110ce16cd1cd2925fa91c5ca7629f5edbf8

WIFI_HI3861L_LICENSE = GPL-2.0
WIFI_HI3861L_LICENSE_FILES = LICENSE

WIFI_HI3861L_DEPENDENCIES = linux

# Read by the WIFI_ADD_DRIVER template in package/wifi/wifi.mk.
# S36wireless modprobes the driver; the driver reports the card to MSC1 itself.
HI3861L_MODULE_NAME = hichannel
HI3861L_MODULE_OPTS =

WIFI_HI3861L_MODULE_SUBDIRS = hichannel
WIFI_HI3861L_MODULE_MAKE_OPTS = \
	KDIR=$(LINUX_DIR) \
	ARCH=$(KERNEL_ARCH) \
	CROSS_COMPILE=$(TARGET_CROSS)

# Package-specific name: other wifi packages define LINUX_CONFIG_LOCALVERSION
# from the board config, and whichever Make reads last wins.
WIFI_HI3861L_KERN_LOCALVER = $(call qstrip,$(shell \
	awk -F= '/^CONFIG_LOCALVERSION=/ {v=$$2} END {print v}' \
		$(LINUX_DIR)/.config 2>/dev/null))

# MSC1 as stock runs it: bank B, 1-bit (D1 = PB11 is the WLAN_INT GPIO),
# DMA, 24 MHz. PIO mode and 12 MHz were debugging settings that changed
# nothing. Wireless extensions give wlan0 its /proc/net/wireless entry;
# cfg80211/mac80211 are not used.
define WIFI_HI3861L_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_DISABLE_OPT,CONFIG_MMC1_PIO_MODE)
	$(call KCONFIG_ENABLE_OPT,CONFIG_JZMMC_V12_MMC1)
	$(call KCONFIG_ENABLE_OPT,CONFIG_JZMMC_V12_MMC1_PB_1BIT)
	$(call KCONFIG_SET_OPT,CONFIG_MMC1_MAX_FREQ,24000000)
	$(call KCONFIG_ENABLE_OPT,CONFIG_WLAN)
	$(call KCONFIG_ENABLE_OPT,CONFIG_WIRELESS)
	$(call KCONFIG_ENABLE_OPT,CONFIG_WIRELESS_EXT)
	$(call KCONFIG_ENABLE_OPT,CONFIG_WEXT_CORE)
	$(call KCONFIG_ENABLE_OPT,CONFIG_WEXT_PROC)
	$(call KCONFIG_DISABLE_OPT,CONFIG_MAC80211)
	$(call KCONFIG_DISABLE_OPT,CONFIG_CFG80211)
endef

# The local site method rsyncs the working tree, build leftovers included.
define WIFI_HI3861L_CLEAN_STALE
	find $(@D) \( -name '*.o' -o -name '*.ko' -o -name '.*.cmd' -o -name '*.mod.c' \
		-o -name 'Module.symvers' -o -name 'modules.order' \) -delete
	rm -rf $(@D)/hichannel/.tmp_versions
endef
WIFI_HI3861L_PRE_BUILD_HOOKS += WIFI_HI3861L_CLEAN_STALE

define WIFI_HI3861L_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 -d \
		$(TARGET_DIR)/usr/lib/modules/3.10.14$(WIFI_HI3861L_KERN_LOCALVER)
	touch \
		$(TARGET_DIR)/usr/lib/modules/3.10.14$(WIFI_HI3861L_KERN_LOCALVER)/modules.builtin.modinfo
	$(INSTALL) -D -m 0755 $(WIFI_HI3861L_PKGDIR)/files/hi3861d-run \
		$(TARGET_DIR)/usr/sbin/hi3861d-run
	$(INSTALL) -D -m 0755 $(WIFI_HI3861L_PKGDIR)/files/hi3861-net \
		$(TARGET_DIR)/usr/sbin/hi3861-net
	$(INSTALL) -D -m 0755 $(WIFI_HI3861L_PKGDIR)/files/hi3861-pb10 \
		$(TARGET_DIR)/usr/sbin/hi3861-pb10
	$(INSTALL) -D -m 0755 $(WIFI_HI3861L_PKGDIR)/files/hi3861-portal \
		$(TARGET_DIR)/usr/sbin/hi3861-portal
endef

# inittab comes from the rootfs overlay, which is copied after every package
# install and finalize hook, so it is edited on the image copy instead.
define WIFI_HI3861L_INITTAB
	$(WIFI_HI3861L_PKGDIR)/inittab-hook.sh $(TARGET_DIR)/etc/inittab
endef
ifeq ($(BR2_PACKAGE_WIFI_HI3861L),y)
ROOTFS_PRE_CMD_HOOKS += WIFI_HI3861L_INITTAB
endif

$(eval $(kernel-module))
$(eval $(generic-package))
