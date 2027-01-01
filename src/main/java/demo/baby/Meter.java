package demo.baby;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.regex.Pattern;

/** How long each kernel takes, as TornadoVM's profiler measured it. */
final class Meter {

    private static final Pattern TASK = Pattern.compile("\"(?:wall|story)\\.(\\w+)\"\\s*:\\s*\\{([^}]*)}"), TIME = Pattern.compile("\"TASK_KERNEL_TIME\"\\s*:\\s*\"(\\d+)\"");

    /** @param log of the profiler; if a kernel is there more than once, the last one counts @return ms of each kernel */
    static Map<String, Double> read(String log) {
        var all = new LinkedHashMap<String, Double>();
        for (var task = TASK.matcher(log); task.find();) {
            var time = TIME.matcher(task.group(2));
            if (time.find()) {
                all.put(task.group(1), Long.parseLong(time.group(1)) / 1e6);
            }
        }
        return all;
    }

    private Meter() {
    }
}
