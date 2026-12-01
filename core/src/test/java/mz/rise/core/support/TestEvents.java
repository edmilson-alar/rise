package mz.rise.core.support;

import java.util.List;
import java.util.concurrent.CopyOnWriteArrayList;

import mz.rise.core.identity.api.GuestSignedIn;

import org.springframework.boot.test.context.TestComponent;
import org.springframework.context.event.EventListener;

/** Records events published by the core, whatever thread published them. */
@TestComponent
public class TestEvents {

    private final List<GuestSignedIn> guestSignIns = new CopyOnWriteArrayList<>();

    @EventListener
    void on(GuestSignedIn event) {
        guestSignIns.add(event);
    }

    public List<GuestSignedIn> guestSignIns() {
        return List.copyOf(guestSignIns);
    }
}
