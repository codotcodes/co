package main

import (
	"fmt"
	"os"

	"git.toasty.sh/toasty/toasty/internal/cli"
)

func main() {
	if err := cli.Run(os.Args[1:], os.Stdin, os.Stdout, os.Stderr); err != nil {
		fmt.Fprintln(os.Stderr, "toasty:", err)
		os.Exit(1)
	}
}
