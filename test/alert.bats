#!/usr/bin/env bats

# shellcheck source=test/ram_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/ram_helpers.bash"

sample() {
  lib_run ram "ram_revamped_load; ram_revamped_refresh; printf \"stored=%s\\n\" \"\${RAM_REVAMPED_STORED}\""
}

reading() {
  meminfo "MemTotal:       1000000 kB
MemAvailable:    $((1000000 - $1 * 10000)) kB"
}

episode() {
  reading "$1"
  sample
}

notifier_says() {
  quiet notify-send 'printf "%s\n" "$*" >>"'"${FAKE}"'/notices"'
}

notices() {
  cat "${FAKE}/notices" 2>/dev/null || :
}

@test "alert - at 0, the default, a high reading sends nothing and remembers nothing" {
  # Arrange
  notifier_says
  reading 93

  # Act
  sample

  # Assert
  holds percent 93
  holds notified ""
  run notices
  [[ -z "${output}" ]]
}

@test "alert - one notification when the memory reaches the high tier, with the reading in the message" {
  # Arrange
  notifier_says
  option notify 1
  episode 70

  # Act
  episode 93

  # Assert
  holds notified 1
  run notices
  [[ "${output}" == "-- Memory almost full RAM is at 93%." ]]
}

@test "alert - a memory that stays high sends no second notification" {
  # Arrange
  notifier_says
  option notify 1
  episode 93

  # Act
  episode 95

  # Assert
  holds notified 1
  run notices
  [[ "${#lines[@]}" -eq 1 ]]
}

@test "alert - leaving the high tier re-arms and sends nothing" {
  # Arrange
  notifier_says
  option notify 1
  episode 93

  # Act
  episode 60

  # Assert
  holds notified 0
  run notices
  [[ "${#lines[@]}" -eq 1 ]]
}

@test "alert - a second crossing after leaving sends again" {
  # Arrange
  notifier_says
  option notify 1
  episode 93
  episode 60

  # Act
  episode 96

  # Assert
  holds notified 1
  run notices
  [[ "${output}" == "-- Memory almost full RAM is at 93%.
-- Memory almost full RAM is at 96%." ]]
}

@test "alert - two refreshes in one process, as the daemon runs them, send one notification" {
  # Arrange
  notifier_says
  option notify 1
  reading 93

  # Act
  lib_run ram "ram_revamped_load; ram_revamped_refresh; ram_revamped_refresh"

  # Assert
  holds notified 1
  run notices
  [[ "${output}" == "-- Memory almost full RAM is at 93%." ]]
}

@test "alert - a reading below the high tier sends nothing and remembers nothing" {
  # Arrange
  notifier_says
  option notify 1

  # Act
  episode 84

  # Assert
  holds notified ""
  run notices
  [[ -z "${output}" ]]
}

@test "alert - the high tier follows the high_thresh option" {
  # Arrange
  notifier_says
  option notify 1
  option high_thresh 95

  # Act
  episode 93

  # Assert
  holds notified ""
  run notices
  [[ -z "${output}" ]]
}

@test "alert - a sample that read no figure keeps the notified state and sends nothing" {
  # Arrange
  notifier_says
  option notify 1
  episode 93
  meminfo "SwapTotal:       2048000 kB"

  # Act
  sample

  # Assert
  holds percent ""
  holds notified 1
  run notices
  [[ "${#lines[@]}" -eq 1 ]]
}

@test "alert - a write tmux refuses sends nothing and stores nothing, so no refresh repeats it" {
  # Arrange
  notifier_says
  option notify 1
  reading 93
  : >"${FAKE}/refused"

  # Act
  sample

  # Assert
  [[ "${output}" == "stored=0" ]]
  holds notified ""
  run notices
  [[ -z "${output}" ]]
}

@test "alert - without a notifier the crossing is still remembered and nothing fails" {
  # Arrange
  option notify 1
  reading 93

  # Act
  sample

  # Assert
  [[ "${output}" == "stored=1" ]]
  holds notified 1
}
