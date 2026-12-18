# Sourced by the Drupal run.sh scripts after nginx_exec is defined.
#
# nginx's check-ready only proves that nginx itself answers (/.healthz is
# served by nginx). php-fpm in the drupal container may still be starting, and
# until it accepts connections nginx answers every PHP request with
# 502 Bad Gateway. Wait, with a bounded timeout, until the backend answers so
# that the endpoint checks see Drupal's own responses. Only gateway errors are
# waited out: any other status is left for the checks to assert.
wait_for_backend() {
    local timeout="${1:-60}"
    local status

    for _ in $(seq 1 "${timeout}"); do
        status=$(nginx_exec curl -s -o /dev/null -I -w '%{http_code}' "localhost" || true)
        case "${status}" in
            ""|000|502|504) sleep 1 ;;
            *) return 0 ;;
        esac
    done

    echo "Drupal backend did not answer within ${timeout}s (last status: ${status})"
    return 1
}
