/**
 * Notifications module of Rise Core. See the R1 Technical Design, section 3, for what it owns,
 * its responsibilities and the events it publishes. Other modules may only use its
 * {@code api} package or react to its events.
 */
@org.springframework.modulith.ApplicationModule(displayName = "Notifications")
package mz.rise.core.notifications;
