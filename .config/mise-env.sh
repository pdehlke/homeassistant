# Each secret is set to its 1Password reference, for `op run` to resolve. A value already
# resolved by `op run` (one that is set and not a reference) is left alone, so a shell started
# under op-claude keeps the real secret instead of having mise reset it to the reference.
if [[ ! -f /.dockerenv ]]; then
	export CONTAINER_EXTRA_MOUNTS='/Users/pde/src/github.com/pdehlke/homie-dashboard'
	[[ -n "${HA_TOKEN:-}" && "$HA_TOKEN" != op://* ]] || export HA_TOKEN='op://HomeAssistant/HA_TOKEN/password'
	[[ -n "${HA_EDIT_KEY:-}" && "$HA_EDIT_KEY" != op://* ]] || export HA_EDIT_KEY='op://HomeAssistant/HA_EDIT_KEY/private key'
	[[ -n "${HOMIE_USERNAME:-}" && "$HOMIE_USERNAME" != op://* ]] || export HOMIE_USERNAME='op://HomeAssistant/HOMIE_PASSWORD/username'
	[[ -n "${HOMIE_PASSWORD:-}" && "$HOMIE_PASSWORD" != op://* ]] || export HOMIE_PASSWORD='op://HomeAssistant/HOMIE_PASSWORD/password'
	[[ -n "${HOMIE_TOKEN:-}" && "$HOMIE_TOKEN" != op://* ]] || export HOMIE_TOKEN='op://HomeAssistant/HOMIE_TOKEN/password'
fi
