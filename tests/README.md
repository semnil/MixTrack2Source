# Audio regression tests

[日本語](README.ja.md)

The harness runs synthetic audio through the plugin and a real libobs instance.
It creates temporary configuration and an offscreen graphics context without
launching the OBS application or opening microphones or speakers.

On macOS with Xcode Command Line Tools and Python 3.9 or later, run from the repository root:

```sh
mkdir -p work
bash tests/prepare-audio-deps.sh work/audio-deps
python3 tests/run-audio-mix.py --deps work/audio-deps --results work/audio-results --sanitize --check-mutex
```

Dependency preparation downloads OBS 32.1.0, its matching source headers, and SIMDe 0.8.2.
Add `33.1.0` after the directory to download that OBS version instead. Use a separate directory
for each version and a new directory for each result set. The runner records input hashes, process
statuses, audio samples, timestamps, notification arrivals, and JSON assessments.

The checks compare pulse counts, amplitudes, source timestamps, and independently
aligned PCM sample positions. Each serial routing stage must add exactly one
1,024-sample block within a one-sample measurement tolerance. Feedback loops must
produce silence at participating instances and resume after the loop is broken.
The registry-contention case holds the instance list busy and verifies that audio
callbacks keep delivering timestamped silence instead of waiting. The enumeration
case changes the input track while OBS holds its source-list lock.
Monitor-only cases check source capture callbacks and final track output, including
switches back to monitoring with output, three-instance routes, and branched routes.
OBS 33 has no monitor-only type, so there these cases mute the monitored source instead.
An unavailable monitor device prevents speaker playback; physical monitoring is not tested.
`mute-live` mutes one instance of a feedback loop and unmutes it: the other instance passes
audio only while the loop is broken. The audio thread is kept waiting for 120 ms after the mute,
and while the instance is unmuted for 60 ms, so a mute seen only from the audio callback fails.
`mute-edge` mutes the instance while OBS still buffers a pulse from before the change, and that
pulse must not repeat. A second mute call changes nothing. A run fails if OBS logs a deprecated call.
Cases that change routing, visibility, muting, monitoring, the transition, or the registry
lock between pulses feed silent input blocks until every captured track has mixed the audio
up to 100 ms before the scheduled change. After the change, silent blocks continue until the
input timestamps reach the time of the change, so the next pulse follows the change by at least
50 ms. In `hybrid-edge`, the change coincides with that block's pulse. `mute-edge` mutes the
instance 150 ms after a pulse without waiting; only a fixed buffer of 256 ms is sure to hold that
pulse at the change. The input timestamps stay continuous, and a delayed audio or main thread
cannot move a pulse to the other side of a change.
`fade-power` fades between scenes with an equal-power curve, which no transition included with
OBS uses. Before OBS 32, a transition adds both scene gains for a source that is in both scenes.
With this curve that sum exceeds 1, so the check divides it out of the routed audio there.
The `late-source` case delays one producer by 20 ms and uses 64 ms of fixed OBS
buffering so its input timestamps can be checked strictly. Other cases use the
default dynamic buffering. `--buffer-ms 64`, `--buffer-ms 128`, and `--buffer-ms 256`
select a fixed buffer for all cases; CI uses 256 ms. Maximum input delivery delay, including
silent packets, is recorded per source. Pulse counts, amplitudes, input timestamps,
and per-stage delay keep the same acceptance limits in every configuration.
These are test configurations, not plugin settings.

Notification arrival differences are reported separately. They have no upper
acceptance limit in the routing regression test. To evaluate the unfulfilled
16 ms target from issue #7 explicitly:

```sh
python3 tests/check-notification.py work/audio-results --limit-ms 16
```

That command fails when the target is exceeded; passing the routing regression
does not mean issue #7 is resolved. `--source PATH` tests another plugin revision
with the same harness. `--cases` selects named scenarios, and `--rate` selects
44.1, 48, or 96 kHz (48 kHz by default).

Maintainers run the harness when changing audio routing. The `Audio regression`
GitHub Actions workflow runs it on macOS with OBS 32.1.0 and 33.1.0 for pull requests
and default-branch pushes affecting `src`, `tests`, or the workflow itself.
