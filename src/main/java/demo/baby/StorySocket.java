package demo.baby;

import io.quarkus.websockets.next.OnClose;
import io.quarkus.websockets.next.OnTextMessage;
import io.quarkus.websockets.next.WebSocket;
import io.quarkus.websockets.next.WebSocketConnection;
import jakarta.inject.Inject;
import java.util.Map;
import java.util.Random;
import org.jboss.logging.Logger;
import tools.jackson.databind.ObjectMapper;

/** Tells a story, piece by piece. As long as this line is open, the machines are a language model. */
@WebSocket(path = "/story")
public class StorySocket {

    private static final int LONGEST = 200; // letters that a visitor may begin with

    /** @param begin how the story begins, or null if the page only wants to know what the chosen machine does @param luck another story each time */
    public record Wish(String begin, boolean luck) {
    }

    @Inject
    Room room;
    @Inject
    ObjectMapper json;
    private Object mine;

    @OnTextMessage
    void wish(String text, WebSocketConnection page) {
        var wish = json.readValue(text, Wish.class);
        if (room.doing() != null) {
            send(page, Map.of("trouble", room.doing()));
        } else if (wish.begin == null) {
            send(page, Map.of("says", room.says()));
        } else {
            String begin = wish.begin.substring(0, Math.min(LONGEST, wish.begin.length()));
            mine = page.id();
            room.tell(mine, begin, wish.luck ? new Random() : null, parts -> send(page, Map.of("parts", parts)), (piece, guesses) -> send(page, Map.of("piece", piece, "guesses", guesses)), () -> send(page, Map.of("over", true)));
        }
    }

    @OnClose
    void close() {
        if (mine != null) {
            room.quiet(mine);
        }
    }

    private void send(WebSocketConnection page, Object news) {
        if (page.isOpen()) {
            page.sendText(json.writeValueAsString(news)).subscribe().with(done -> { }, e -> Logger.getLogger("Baby1948").debug("Nobody is there", e));
        }
    }
}
