package demo.baby;

import io.quarkus.runtime.StartupEvent;
import io.quarkus.websockets.next.OnTextMessage;
import io.quarkus.websockets.next.WebSocket;
import io.quarkus.websockets.next.WebSocketConnection;
import io.vertx.core.buffer.Buffer;
import jakarta.enterprise.event.Observes;
import jakarta.inject.Inject;
import jakarta.inject.Singleton;
import java.util.Map;
import org.eclipse.microprofile.config.inject.ConfigProperty;
import org.jboss.logging.Logger;
import tools.jackson.databind.ObjectMapper;

/** The page asks for one picture after the other, and says from where it looks. */
@Singleton
@WebSocket(path = "/wall")
public class WallSocket {

    private static final Logger LOG = Logger.getLogger("Baby1948");

    @Inject
    Room room;
    @Inject
    ObjectMapper json;
    @ConfigProperty(name = "quarkus.http.port")
    int port;

    void start(@Observes StartupEvent event) {
        room.open();
        LOG.infof("open http://localhost:%d", port);
    }

    @OnTextMessage
    void look(String text, WebSocketConnection page) {
        String doing = room.doing();
        if (doing != null) {
            send(page, json.writeValueAsString(Map.of("doing", doing)));
            return;
        }
        var picture = room.picture(json.readValue(text, Room.Look.class));
        if (page.isOpen()) {
            page.sendBinary(Buffer.buffer(picture)).subscribe().with(done -> { }, e -> LOG.debug("Nobody is there", e)); // the page left just now
        }
    }

    private static void send(WebSocketConnection page, String text) {
        if (page.isOpen()) {
            page.sendText(text).subscribe().with(done -> { }, e -> LOG.debug("Nobody is there", e));
        }
    }
}
