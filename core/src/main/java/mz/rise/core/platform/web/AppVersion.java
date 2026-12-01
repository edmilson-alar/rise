package mz.rise.core.platform.web;

import java.util.Optional;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** A semantic app version (major.minor.patch); pre-release and build suffixes are ignored. */
record AppVersion(int major, int minor, int patch) implements Comparable<AppVersion> {

    private static final Pattern FORMAT = Pattern.compile("^(\\d{1,6})\\.(\\d{1,6})\\.(\\d{1,6})([-+].*)?$");

    static Optional<AppVersion> parse(String text) {
        if (text == null) {
            return Optional.empty();
        }
        Matcher m = FORMAT.matcher(text.trim());
        if (!m.matches()) {
            return Optional.empty();
        }
        return Optional.of(new AppVersion(Integer.parseInt(m.group(1)), Integer.parseInt(m.group(2)),
                Integer.parseInt(m.group(3))));
    }

    static boolean isValid(String text) {
        return parse(text).isPresent();
    }

    @Override
    public int compareTo(AppVersion other) {
        int c = Integer.compare(major, other.major);
        if (c == 0) {
            c = Integer.compare(minor, other.minor);
        }
        return c != 0 ? c : Integer.compare(patch, other.patch);
    }
}
