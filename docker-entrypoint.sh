#!/bin/bash
# draw.io 二次开发版 entrypoint - 基于 jgraph/docker-drawio

LETS_ENCRYPT_ENABLED=${LETS_ENCRYPT_ENABLED:-false}
PUBLIC_DNS=${PUBLIC_DNS:-'draw.example.com'}
ORGANISATION_UNIT=${ORGANISATION_UNIT:-'Cloud Native Application'}
ORGANISATION=${ORGANISATION:-'example inc'}
CITY=${CITY:-'Paris'}
STATE=${STATE:-'Paris'}
COUNTRY_CODE=${COUNTRY_CODE:-'FR'}
KEYSTORE_PASS=${KEYSTORE_PASS:-'V3ry1nS3cur3P4ssw0rd'}
KEY_PASS=${KEY_PASS:-$KEYSTORE_PASS}

echo "Init PreConfig.js"
echo "(function() {" > $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo " try {" >> $CATALINA_HOME/webapps/draw/js/PreConfig.js
echo " var s = document.createElement('meta');" >> $CATALINA_HOME/webapps/draw/js/PreConfig.js
if [[ -z "${DRAWIO_GITLAB_ID}" ]]; then
 echo " s.setAttribute('content', '${DRAWIO_CSP_HEADER:-default-src \'self\'; script-src \'self\' https://storage.googleapis.com https://apis.google.com https://docs.google.com https://code.jquery.com \'unsafe-inline\'; connect-src \'self\' https://*.dropboxapi.com https://api.trello.com https://api.github.com https://raw.githubusercontent.com https://*.googleapis.com https://*.googleusercontent.com https://graph.microsoft.com https://*.1drv.com https://*.sharepoint.com https://gitlab.com https://*.google.com https://fonts.gstatic.com https://fonts.googleapis.com; img-src * data:; media-src * data:; font-src * about:; style-src \'self\' \'unsafe-inline\' https://fonts.googleapis.com; frame-src \'self\' https://*.google.com;}');" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
else
 echo " s.setAttribute('content', '${DRAWIO_CSP_HEADER:-default-src \'self\'; script-src \'self\' $DRAWIO_GITLAB_URL https://*.dropboxapi.com https://api.trello.com https://api.github.com https://raw.githubusercontent.com https://*.googleapis.com https://*.googleusercontent.com https://graph.microsoft.com https://*.1drv.com https://*.sharepoint.com https://gitlab.com https://*.google.com https://fonts.gstatic.com https://fonts.googleapis.com; img-src * data:; media-src * data:; font-src * about:; style-src \'self\' \'unsafe-inline\' https://fonts.googleapis.com; frame-src \'self\' https://*.google.com;}');" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
fi
echo " s.setAttribute('http-equiv', 'Content-Security-Policy');" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo " var t = document.getElementsByTagName('meta')[0];" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo " t.parentNode.insertBefore(s, t);" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo " } catch (e) {} // ignore" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo "})();" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js

if [[ "${DRAWIO_SELF_CONTAINED}" ]]; then
 echo "window.EXPORT_URL = '/service/0';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
 echo "window.PLANT_URL = '/service/1';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
elif [[ "${EXPORT_URL}" ]]; then
 echo "window.EXPORT_URL = '/service/0';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
fi

if [[ -n "$DRAWIO_SERVER_URL" ]]; then
 DRAWIO_BASE_URL_VALUE="${DRAWIO_SERVER_URL%/}"
else
 DRAWIO_BASE_URL_VALUE="http://localhost:8080/drawio"
fi

echo "window.DRAWIO_SERVER_URL = '${DRAWIO_SERVER_URL}';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo "window.DRAWIO_BASE_URL = '${DRAWIO_BASE_URL_VALUE}';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js

echo "window.DRAWIO_VIEWER_URL = '${DRAWIO_VIEWER_URL}';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo "window.DRAWIO_LIGHTBOX_URL = '${DRAWIO_LIGHTBOX_URL}';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo "window.DRAW_MATH_URL = 'math4/es5';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo "window.DRAWIO_CONFIG = ${DRAWIO_CONFIG:-null};" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo "urlParams['sync'] = 'manual';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo "urlParams['db'] = '0';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo "urlParams['gh'] = '0';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
echo "urlParams['tr'] = '0';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js

if [[ -z "${DRAWIO_GOOGLE_CLIENT_ID}" ]]; then
 echo "urlParams['gapi'] = '0';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
fi
if [[ -z "${DRAWIO_MSGRAPH_CLIENT_ID}" ]]; then
 echo "urlParams['od'] = '0';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
fi
if [[ -z "${DRAWIO_GITLAB_ID}" ]]; then
 echo "urlParams['gl'] = '0';" >> $CATALINA_HOME/webapps/drawio/js/PreConfig.js
fi

echo "window.ICONSEARCH_PATH = null;" >> $CATALINA_HOME/webapps/drawio/js/PostConfig.js
echo "EditorUi.enableLogging = false;" >> $CATALINA_HOME/webapps/drawio/js/PostConfig.js
if [[ -z "${DRAWIO_CLOUD_CONVERT_APIKEY}" ]]; then
 echo "window.EMF_CONVERT_URL = null;" >> $CATALINA_HOME/webapps/drawio/js/PostConfig.js
else
 echo "window.EMF_CONVERT_URL = '/convert';" >> $CATALINA_HOME/webapps/drawio/js/PostConfig.js
fi
if [[ "${DRAWIO_SELF_CONTAINED}" ]]; then
 echo "EditorUi.enablePlantUml = true;" >> $CATALINA_HOME/webapps/drawio/js/PostConfig.js
fi
echo "App.prototype.isDriveDomain = function() { return true; }" >> $CATALINA_HOME/webapps/drawio/js/PostConfig.js

exec "$@"
