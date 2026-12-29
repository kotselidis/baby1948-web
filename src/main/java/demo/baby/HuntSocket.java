package demo.baby;

import io.quarkus.websockets.next.OnTextMessage;
import io.quarkus.websockets.next.WebSocket;
import io.quarkus.websockets.next.WebSocketConnection;
import jakarta.inject.Inject;
import jakarta.inject.Singleton;
import java.util.List;
import java.util.concurrent.atomic.AtomicBoolean;
import org.jboss.logging.Logger;
import tools.jackson.databind.ObjectMapper;

/** The page wants a program that gives a certain number. The GPU and one core of the CPU look for it, one after the other, so that nobody disturbs. */
@Singleton
@WebSocket(path = "/hunt")
public class HuntSocket {

    private static final double LONGEST = 10; // seconds for each
    private static final int NEVER = 123456789; // for warming up

    /** @param tried programs until it was found, or until the time was over */
    public record News(String way, boolean over, boolean found, double tried, double seconds, List<Integer> program, String trouble) {
    }

    private record Runner(String name, Hunt.Way way) {
    }

    @Inject
    Room room;
    @Inject
    ObjectMapper json;
    private final AtomicBoolean busy = new AtomicBoolean();
    private List<Runner> runners;

    @OnTextMessage
    void hunt(String text, WebSocketConnection page) {
        if (room.doing() != null || !busy.compareAndSet(false, true)) {
            send(page, new News(null, true, false, 0, 0, null, "Another search is still running"));
            return;
        }
        try {
            int wanted = Integer.parseInt(text.strip());
            if (runners == null) {
                runners = List.of(new Runner("gpu", new Hunt.OnGpu()), new Runner("plain", new Hunt.Plain()));
            }
            for (var runner : runners) {
                if (runner.name.equals("gpu")) {
                    room.alone(() -> look(runner, wanted, page));
                } else {
                    look(runner, wanted, page);
                }
            }
        } catch (NumberFormatException e) {
            send(page, new News(null, true, false, 0, 0, null, "This is not a number"));
        } finally {
            busy.set(false);
        }
    }

    private boolean look(Runner runner, int wanted, WebSocketConnection page) {
        for (int n = 0; n < 5; n++) {
            runner.way.find(n, NEVER);
        }
        long begin = System.nanoTime(), told = begin;
        for (int round = 0; page.isOpen(); round++) {
            int hit = runner.way.find(round, wanted);
            long now = System.nanoTime();
            double seconds = (now - begin) / 1e9, before = (double) round * runner.way.batch();
            if (hit >= 0) {
                var program = Hunt.program(round, hit);
                var check = new Baby(program).run(Hunt.STEPS);
                if (!check.stopped || check.accumulator != wanted) {
                    throw new IllegalStateException("The simulator does not agree");
                }
                if (runner.name.equals("gpu")) {
                    room.load(program);
                }
                send(page, new News(runner.name, true, true, before + hit + 1, seconds, java.util.Arrays.stream(program).boxed().toList(), null));
                return true;
            }
            if (seconds > LONGEST) {
                send(page, new News(runner.name, true, false, before + runner.way.batch(), seconds, null, null));
                return false;
            }
            if (now - told > 100_000_000) {
                told = now;
                send(page, new News(runner.name, false, false, before + runner.way.batch(), seconds, null, null));
            }
        }
        return false;
    }

    private void send(WebSocketConnection page, News news) {
        if (page.isOpen()) {
            page.sendText(json.writeValueAsString(news)).subscribe().with(done -> { }, e -> Logger.getLogger("Baby1948").debug("Nobody is there", e)); // the page left just now
        }
    }
}
