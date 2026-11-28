#!/usr/bin/env bash
# SMB-01: Samba 4.25.1 client libraries (libsmbclient) for Dolphin smb://. Source GPG-checked (Samba Distribution
# Verification Key, fp 9147A339719518EE9011BCB54793916113084025), sha256 7f367545...428d. Client-only build, no AD DC.
set -euo pipefail
export PERL5LIB=$HOME/alpbahos-r53/kaynak-smb/perl5/lib/perl5   # Parse::Yapp 1.21 (CPAN, sha256 3810e998...), build-time only
export PATH=$HOME/alpbahos-r53/kaynak-smb/perl5/bin:$PATH
K=$HOME/alpbahos-r53/kaynak-smb; B=$K/build; ST=$HOME/alpbahos-r53/stage-smb
rm -rf "$B" "$ST"; mkdir -p "$B" "$ST"; cd "$B"
tar xf $K/samba-4.25.1.tar.gz; cd samba-4.25.1
./configure --prefix=/usr --sysconfdir=/etc --localstatedir=/var --with-piddir=/run/samba \
  --libdir=/usr/lib --with-modulesdir=/usr/lib/samba --with-privatelibdir=/usr/lib/samba \
  --without-ad-dc --without-json --without-ldap --without-ads --without-pam --without-winbind \
  --without-acl-support --without-quotas --without-gpgme --without-libarchive --disable-cups --disable-iprint \
  --without-dmapi --without-utmp --without-systemd --without-lttng --disable-python \
  --bundled-libraries=ALL --enable-fhs -j4 > $K/configure.log 2>&1
make -j4 > $K/build.log 2>&1
make install DESTDIR=$ST > $K/install.log 2>&1
ls -la $ST/usr/lib/libsmbclient.so* ; echo SMB_BITTI
