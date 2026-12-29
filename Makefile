PREFIX ?= $(HOME)/.local
BINDIR = $(DESTDIR)$(PREFIX)/bin
MANDIR = $(DESTDIR)$(PREFIX)/share/man/man1

.PHONY: install uninstall check

install:
	install -Dm755 clam-focus.sh "$(BINDIR)/clam-focus.sh"
	ln -sfnT clam-focus.sh "$(BINDIR)/clam-focus"
	install -Dm644 clam-focus.1 "$(MANDIR)/clam-focus.1"
	ln -sfnT clam-focus.1 "$(MANDIR)/clam-focus.sh.1"

uninstall:
	rm -f "$(BINDIR)/clam-focus" "$(BINDIR)/clam-focus.sh"
	rm -f "$(MANDIR)/clam-focus.1" "$(MANDIR)/clam-focus.sh.1"

check:
	bash -n clam-focus.sh
	bash test.sh
