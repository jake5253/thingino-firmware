################################################################################
#
# hi3861-power: battery power manager for Hi3861L cameras
#
# Scripts only, kept in this package (see README.md). hi3861d.mk builds
# hi3861d with STANDBY=1 when this package is selected.
#
################################################################################

HI3861_POWER_LICENSE = MIT

define HI3861_POWER_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(HI3861_POWER_PKGDIR)/files/hi3861-power \
		$(TARGET_DIR)/usr/sbin/hi3861-power
	$(INSTALL) -D -m 0755 $(HI3861_POWER_PKGDIR)/files/hi3861-event \
		$(TARGET_DIR)/usr/sbin/hi3861-event
	$(INSTALL) -D -m 0644 $(HI3861_POWER_PKGDIR)/files/hi3861-power.conf \
		$(TARGET_DIR)/etc/hi3861-power.conf
	$(INSTALL) -d -m 0755 $(TARGET_DIR)/etc/hi3861-event.d
endef

# inittab comes from the rootfs overlay (see wifi-hi3861l.mk), so the entry
# is added to the image copy.
define HI3861_POWER_INITTAB
	grep -q hi3861-power $(TARGET_DIR)/etc/inittab || \
		echo '::respawn:/usr/sbin/hi3861-power' >> $(TARGET_DIR)/etc/inittab
endef
ifeq ($(BR2_PACKAGE_HI3861_POWER),y)
ROOTFS_PRE_CMD_HOOKS += HI3861_POWER_INITTAB
endif

$(eval $(generic-package))
