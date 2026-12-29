package demo.baby;

import jakarta.inject.Inject;
import jakarta.inject.Singleton;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.util.Map;
import java.util.Properties;
import java.util.TreeMap;
import uk.ac.manchester.tornado.api.TornadoExecutionPlan;

/** What is under the hood, for the page: which GPU, and how long each kernel takes. A browser does not say how busy the GPU and the CPU are. */
@Singleton
@Path("/api/tech")
public class Engine {

    /** @param load of the whole GPU, also from other programs, in percent, or -1 if nobody tells @param memory of it in use, in bytes, or -1 */
    public record Gpu(String name, String backend, int cores, int load, long memory) {
    }

    /** @param kernels ms of each @param cpu percent of all cores together, that this program uses, or -1 @param heap or -1 */
    public record Tech(Gpu gpu, Map<String, Double> kernels, Map<String, String> versions, String java, double cpu, int cores, long heap) {
    }

    @Inject
    Room room;
    private final Map<String, String> versions = versions();
    private Gpu gpu;

    static Map<String, String> versions() {
        try (var in = Engine.class.getResourceAsStream("/data/versions.properties")) {
            var all = new Properties();
            all.load(in);
            var names = new TreeMap<String, String>();
            all.forEach((k, v) -> names.put((String) k, ((String) v).replace("-jdk22plus", "")));
            return names;
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    @GET
    @Produces("application/json")
    public Tech now() throws Exception {
        if (room.doing() != null) {
            return new Tech(null, Map.of(), versions, Runtime.version().toString(), 0, 0, 0);
        }
        return new Tech(gpu(), room.kernels(), versions, Runtime.version().toString(), -1, 0, -1);
    }

    private Gpu gpu() {
        if (gpu == null) {
            var device = room.alone(TornadoExecutionPlan::getDefaultDevice);
            gpu = new Gpu(device.getPhysicalDevice().getDeviceName().strip(), device.getTornadoVMBackend().name(), 0, -1, -1);
        }
        return gpu;
    }
}
