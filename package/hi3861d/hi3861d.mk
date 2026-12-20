################################################################################
#
# hi3861d: Hi3861L keepalive/control daemon and hi3861ctl
#
################################################################################

HI3861D_SITE_METHOD = local
# Sibling repo in the Thingino-T31_Hi3861 workspace.
HI3861D_SITE = $(abspath $(BR2_EXTERNAL_THINGINO_PATH)/../hi3861d)
HI3861D_VERSION = local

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
