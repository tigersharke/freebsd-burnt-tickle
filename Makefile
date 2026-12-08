PORTNAME=	burnt-tickle
DISTVERSIONPREFIX=	v
DISTVERSION=	0.1.0
CATEGORIES=	deskutils
MASTER_SITES=	GH

MAINTAINER=	your@email
COMMENT=	Lightweight screenshot annotation tool in Tcl/Tk
WWW=		https://github.com/tigersharke/burnt-tickle

LICENSE=	BSD2CLAUSE
LICENSE_FILE=	${WRKSRC}/LICENSE

# Build tkpath against Tk private headers
#BUILD_DEPENDS=	${LOCALBASE}/lib/tclConfig.sh:lang/tcl \
#		${LOCALBASE}/lib/tkConfig.sh:x11-toolkits/tk
# Runtime
RUN_DEPENDS=	import:graphics/ImageMagick7 \
		scrot:graphics/scrot
#		tclsh:lang/tcl \
#		wish:x11-toolkits/tk \
# Tk source for tkInt.h – common pattern:
# extract an extra distfile of tk sources, or depend on a build-only source

USES=		tk:90 gmake
USE_GITHUB=	yes
GH_ACCOUNT=	tigersharke

#WRKSRC=		${WRKDIR}/${PORTNAME}-${DISTVERSION}

# Build vendored tkpath only; app is pure Tcl
do-build:
	cd ${WRKSRC}/vendor/tkpath && \
	  ${SETENV} ${CONFIGURE_ENV} \
	  ./configure --with-tcl=${TCL_LIBDIR} --with-tk=${TK_LIBDIR} \
	    --prefix=${PREFIX} \
	    CPPFLAGS="-I${TK_SRC}/generic -I${TK_SRC}/unix" && \
	  ${MAKE_CMD}

do-install:
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/burnt-tickle
	${MKDIR} ${STAGEDIR}${PREFIX}/lib/burnt-tickle/vendor/tkpath
	# install tkpath .so + pkgIndex + library/tkpath.tcl
	# install src/burnt.tcl as burnt-tickle or libexec script
	${INSTALL_SCRIPT} ${WRKSRC}/files/burnt-tickle.in \
	  ${STAGEDIR}${PREFIX}/bin/burnt-tickle

.include <bsd.port.mk>
