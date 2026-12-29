package demo.baby;

import io.quarkus.websockets.next.OnBinaryMessage;
import io.quarkus.websockets.next.OnClose;
import io.quarkus.websockets.next.WebSocket;
import jakarta.inject.Inject;
import jakarta.inject.Singleton;

/** The page sends the pictures of the webcam, 1024 x 1024 with one byte for each point. Only the newest one is kept, and only in memory. */
@Singleton
@WebSocket(path = "/camera")
public class CameraSocket {

    @Inject
    Room room;

    @OnBinaryMessage
    void picture(byte[] bytes) {
        if (bytes.length == Wall.MANY) {
            room.camera(bytes);
        }
    }

    @OnClose
    void close() {
        room.camera(null);
    }
}
