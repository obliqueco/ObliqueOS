import QtQuick
import QtQuick.Controls
ApplicationWindow { visible:true; title:"Oblique Shell"; flags:Qt.Tool|Qt.FramelessWindowHint; width:330; height:94; x:(Screen.width-width)/2; y:Screen.height-height-18; color:"transparent"; GlassSurface { anchors.fill:parent; anchors.margins:4; Row { anchors.centerIn:parent; spacing:6; Repeater { model:[{n:"Files",g:"▣"},{n:"Terminal",g:"⌁"},{n:"Notes",g:"✎"},{n:"Search",g:"⌕"}]; delegate:AppButton { text:modelData.g; accessibleName:modelData.n; onClicked:launcher.open(modelData.n) } } } } }
