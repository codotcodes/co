package cli

import "os"

// lookupEnv reads TOASTY_<name>, falling back to the earlier CO_<name> so existing
// scripts and sessions keep working after the rename.
func lookupEnv(name string) (string, bool) {
	if value, present := os.LookupEnv("TOASTY_" + name); present {
		return value, true
	}
	return os.LookupEnv("CO_" + name)
}

// getenv is lookupEnv without the presence flag.
func getenv(name string) string {
	value, _ := lookupEnv(name)
	return value
}
