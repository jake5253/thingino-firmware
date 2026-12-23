################################################################################
#
# hi3861-reboot: have the Hi3861L reset the T31
#
################################################################################

HI3861_REBOOT_SITE_METHOD = git
HI3861_REBOOT_SITE = https://github.com/jake5253/hi3861-reboot
HI3861_REBOOT_SITE_BRANCH = main
HI3861_REBOOT_VERSION = 070b11ac1aec92fee2019b412a9ad9a869679201
HI3861_REBOOT_LICENSE = MIT
HI3861_REBOOT_LICENSE_FILES = LICENSE

define HI3861_REBOOT_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -B -C $(@D) CC="$(TARGET_CC)" \
		CFLAGS="$(TARGET_CFLAGS) -std=c99 -D_DEFAULT_SOURCE -Wall -Wextra" \
		hi3861-reboot
endef

define HI3861_REBOOT_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/hi3861-reboot $(TARGET_DIR)/usr/sbin/hi3861-reboot
endef

$(eval $(generic-package))
