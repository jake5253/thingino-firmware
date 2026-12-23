################################################################################
#
# hi3861d: Hi3861L keepalive/control daemon and hi3861ctl
#
################################################################################

HI3861D_SITE_METHOD = git
HI3861D_SITE = https://github.com/jake5253/hi3861d
HI3861D_SITE_BRANCH = main
HI3861D_VERSION = 3602406e76999626d61443b5b84d2cd77c2f16b2
HI3861D_LICENSE = MIT
HI3861D_LICENSE_FILES = LICENSE

# -B: a binary left in the source repo by a manual build must not win.
# CFLAGS replaces the Makefile's own (static, stripped): Buildroot strips.
define HI3861D_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) -B -C $(@D) CC="$(TARGET_CC)" \
		CFLAGS="$(TARGET_CFLAGS) -std=c99 -D_DEFAULT_SOURCE -Wall -Wextra -Wno-unused-parameter" \
		LDFLAGS="$(TARGET_LDFLAGS)" hi3861d hi3861ctl
endef

define HI3861D_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/hi3861d $(TARGET_DIR)/usr/sbin/hi3861d
	$(INSTALL) -D -m 0755 $(@D)/hi3861ctl $(TARGET_DIR)/usr/sbin/hi3861ctl
endef

$(eval $(generic-package))
