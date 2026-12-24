PORTNAME=			burnt-tickle
DISTVERSIONPREFIX=	v
DISTVERSION=		0.2.9.1
CATEGORIES=			deskutils
MASTER_SITES=		GH
DISTFILES+=			tk${TK_DISTVERSION}-src.tar.gz:tksrc

MAINTAINER=		you@example.com
COMMENT=		Lightweight screenshot annotation tool in Tcl/Tk
WWW=			https://github.com/tigersharke/burnt-tickle

LICENSE=		BSD2CLAUSE
LICENSE_FILE=	${WRKSRC}/LICENSE

RUN_DEPENDS=	import:graphics/ImageMagick7 \
				scrot:graphics/scrot \
				slop:x11/slop

USES=			tk:91 gmake gnome
USE_GNOME=		cairo
USE_GITHUB=		yes
GH_ACCOUNT=		tigersharke

# Second distfile: Tk sources for tkInt.h (version must match USES=tk)
TK_DISTVERSION=	9.1.0

# After extract, Tk sources live here (name may be tk9.1.0)
TK_SRC=			${WRKDIR}/tk${TK_DISTVERSION}

do-build:
	cd ${WRKSRC} && ${SETENV} \
		TK_SRC=${TK_SRC} \
		TCL_CONFIG_DIR=${TCL_LIBDIR} \
		TK_CONFIG_DIR=${TK_LIBDIR} \
		${TCLSH} scripts/build-tkpath.tcl
	# Vendored xrectsel (gvalkov); binary for geometry fallback
	cd ${WRKSRC}/vendor/xrectsel && ${MAKE_CMD} all

do-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/burnt-tickle/vendor/tkpath
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/burnt-tickle/bin
	${MKDIR} ${STAGEDIR}${PREFIX}/share/burnt-tickle
	${INSTALL_DATA} ${WRKSRC}/src/burnt.tcl \
		${STAGEDIR}${PREFIX}/lib/burnt-tickle/burnt.tcl
	${INSTALL_DATA} ${WRKSRC}/share/burnt-tickle.conf.example \
		${STAGEDIR}${PREFIX}/share/burnt-tickle/burnt-tickle.conf.example
	cd ${WRKSRC}/vendor/tkpath && \
	  for so in libtcl9tkpath*.so libtkpath*.so; do \
	    if [ -f $${so} ]; then \
	      ${INSTALL_LIB} $${so} \
	        ${STAGEDIR}${PREFIX}/lib/burnt-tickle/vendor/tkpath/; \
	    fi; \
	  done
	${INSTALL_DATA} ${WRKSRC}/vendor/tkpath/pkgIndex.tcl \
		${STAGEDIR}${PREFIX}/lib/burnt-tickle/vendor/tkpath/
	${INSTALL_DATA} ${WRKSRC}/vendor/tkpath/library/tkpath.tcl \
		${STAGEDIR}${PREFIX}/lib/burnt-tickle/vendor/tkpath/tkpath.tcl
	${INSTALL_PROGRAM} ${WRKSRC}/vendor/xrectsel/xrectsel \
		${STAGEDIR}${PREFIX}/lib/burnt-tickle/bin/xrectsel
	${SED} -e 's|%%PREFIX%%|${PREFIX}|g' \
	       -e 's|%%TCLSH%%|${TCLSH}|g' \
		${FILESDIR}/burnt-tickle.in > ${WRKDIR}/burnt-tickle
	${INSTALL_SCRIPT} ${WRKDIR}/burnt-tickle \
		${STAGEDIR}${PREFIX}/bin/burnt-tickle
	${MKDIR} ${STAGEDIR}${PREFIX}/share/applications
	${INSTALL_DATA} ${WRKSRC}/share/applications/burnt-tickle.desktop \
		${STAGEDIR}${PREFIX}/share/applications/

.include <bsd.port.mk>
