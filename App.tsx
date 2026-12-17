import React, { useMemo, useState } from "react";
import {
  Modal,
  Platform,
  Pressable,
  ScrollView,
  StatusBar,
  StyleSheet,
  Text,
  View,
  useWindowDimensions
} from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";

type LayerKind = "Video" | "Audio" | "Text" | "Shape";
type Layer = { id: number; name: string; kind: LayerKind; color: string };

const C = {
  background: "#101012",
  surface: "#202024",
  border: "#303034",
  text: "#F4F4F5",
  muted: "#77777D",
  accent: "#00E6A0"
};

function Glyph({ value, size = 27, color = C.text }: { value: string; size?: number; color?: string }) {
  return <Text style={{ color, fontSize: size, lineHeight: size + 3, textAlign: "center" }}>{value}</Text>;
}

function ToolButton({
  label,
  children,
  onPress,
  disabled = false,
  accent = false,
  width = 38
}: {
  label: string;
  children: React.ReactNode;
  onPress: () => void;
  disabled?: boolean;
  accent?: boolean;
  width?: number;
}) {
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={label}
      disabled={disabled}
      onPress={onPress}
      style={({ pressed }) => [
        styles.toolButton,
        { width, opacity: disabled ? 0.32 : pressed ? 0.65 : 1 },
        accent && styles.accentButton
      ]}
    >
      {children}
    </Pressable>
  );
}

export default function App() {
  const { height, width } = useWindowDimensions();
  const [playing, setPlaying] = useState(false);
  const [locked, setLocked] = useState(false);
  const [fitMode, setFitMode] = useState<"Full" | "Fit">("Full");
  const [addSheetVisible, setAddSheetVisible] = useState(false);
  const [dialog, setDialog] = useState<"settings" | "export" | null>(null);
  const [layers, setLayers] = useState<Layer[]>([]);
  const [selectedLayerId, setSelectedLayerId] = useState<number | null>(null);
  const [frame, setFrame] = useState(0);

  const previewHeight = Math.max(220, Math.min(height * 0.43, width * 0.98, 560));
  const timecode = useMemo(() => {
    const seconds = Math.floor(frame / 30);
    const values = [
      Math.floor(seconds / 3600),
      Math.floor((seconds % 3600) / 60),
      seconds % 60,
      frame % 30
    ];
    return values.map(value => String(value).padStart(2, "0")).join(":");
  }, [frame]);

  const addLayer = (kind: LayerKind) => {
    const colors: Record<LayerKind, string> = {
      Video: "#287B68",
      Audio: "#477B9E",
      Text: "#8B6BC2",
      Shape: "#B47C42"
    };
    const id = Date.now();
    setLayers(current => [{ id, name: kind + " Layer", kind, color: colors[kind] }, ...current]);
    setSelectedLayerId(id);
    setAddSheetVisible(false);
  };

  return (
    <SafeAreaView style={styles.safeArea} edges={["top", "left", "right"]}>
      <StatusBar barStyle="light-content" backgroundColor={C.background} />
      <View style={styles.root}>
        <View style={styles.header}>
          <ToolButton label="Back" onPress={() => {}} width={34}>
            <Glyph value="‹" size={36} />
          </ToolButton>
          <View style={styles.projectTitleWrap}>
            <Text numberOfLines={1} style={styles.projectTitle}>New Project</Text>
            <View style={styles.titleUnderline} />
          </View>
          <ToolButton label={locked ? "Unlock project" : "Lock project"} onPress={() => setLocked(value => !value)}>
            <Glyph value={locked ? "▣" : "▢"} color={locked ? C.accent : C.text} size={27} />
          </ToolButton>
          <ToolButton label="Editor settings" onPress={() => setDialog("settings")}>
            <Glyph value="⚙" size={29} />
          </ToolButton>
          <ToolButton label="Export" onPress={() => setDialog("export")} accent width={46}>
            <Glyph value="↗" color="#06261C" size={29} />
          </ToolButton>
        </View>

        <View style={[styles.preview, { height: previewHeight }]}>
          <View style={styles.previewCanvas}>
            {selectedLayerId !== null && (
              <Text style={styles.previewPlaceholder}>
                {layers.find(layer => layer.id === selectedLayerId)?.name ?? "Composition"}
              </Text>
            )}
          </View>
        </View>

        <View style={styles.transport}>
          <ToolButton label="Undo" disabled onPress={() => {}}><Glyph value="↶" color={C.muted} size={29} /></ToolButton>
          <ToolButton label="Redo" disabled onPress={() => {}}><Glyph value="↷" color={C.muted} size={29} /></ToolButton>
          <ToolButton label="Preview sizing" onPress={() => setFitMode(mode => mode === "Full" ? "Fit" : "Full")} width={46}>
            <View style={styles.fitButton}><Text style={styles.fitText}>{fitMode}</Text></View>
          </ToolButton>
          <ToolButton label="Previous frame" onPress={() => setFrame(value => Math.max(0, value - 1))}>
            <Glyph value="|‹" size={27} />
          </ToolButton>
          <ToolButton label={playing ? "Pause" : "Play"} onPress={() => setPlaying(value => !value)}>
            <Glyph value={playing ? "Ⅱ" : "▶"} size={29} />
          </ToolButton>
          <ToolButton label="Next frame" onPress={() => setFrame(value => value + 1)}>
            <Glyph value="›|" size={27} />
          </ToolButton>
          <ToolButton label="Go to start" onPress={() => setFrame(0)}>
            <Glyph value="[ ]" size={24} />
          </ToolButton>
          <ToolButton label="Add layer" onPress={() => setAddSheetVisible(true)}>
            <Glyph value="▢＋" size={24} />
          </ToolButton>
          <ToolButton label="Fullscreen preview" onPress={() => setFitMode("Full")}>
            <Glyph value="□" size={27} />
          </ToolButton>
        </View>

        <View style={styles.timeline}>
          <View style={styles.playhead} pointerEvents="none">
            <View style={styles.playheadLine} />
          </View>
          <View style={styles.timeReadout} pointerEvents="none">
            <Text style={styles.timecode}>{timecode}</Text>
          </View>

          {layers.length > 0 && (
            <>
              <View style={styles.ruler}>
                {Array.from({ length: 9 }, (_, index) => (
                  <View key={index} style={styles.rulerMark}>
                    <View style={[styles.rulerTick, index % 2 === 0 && styles.rulerTickMajor]} />
                    <Text style={styles.rulerLabel}>
                      {index === 0 ? "00:00" : "00:" + String(index * 5).padStart(2, "0")}
                    </Text>
                  </View>
                ))}
              </View>
              <ScrollView style={styles.trackScroll} contentContainerStyle={styles.trackContent}>
                {layers.map(layer => (
                  <Pressable
                    key={layer.id}
                    accessibilityRole="button"
                    accessibilityLabel={"Select " + layer.name}
                    onPress={() => setSelectedLayerId(layer.id)}
                    style={[styles.layerRow, selectedLayerId === layer.id && styles.layerRowSelected]}
                  >
                    <View style={styles.layerLabel}>
                      <View style={[styles.layerDot, { backgroundColor: layer.color }]} />
                      <Text numberOfLines={1} style={styles.layerName}>{layer.name}</Text>
                    </View>
                    <View style={[styles.layerClip, { borderColor: layer.color, backgroundColor: layer.color + "26" }]}>
                      <Text style={styles.layerClipText}>{layer.kind}</Text>
                    </View>
                  </Pressable>
                ))}
              </ScrollView>
            </>
          )}

          <Pressable
            accessibilityRole="button"
            accessibilityLabel="Add media or layer"
            onPress={() => setAddSheetVisible(true)}
            style={styles.floatingAdd}
          >
            <Text style={styles.floatingAddText}>＋</Text>
          </Pressable>
        </View>
      </View>

      <Modal transparent animationType="slide" visible={addSheetVisible} onRequestClose={() => setAddSheetVisible(false)}>
        <Pressable style={styles.modalBackdrop} onPress={() => setAddSheetVisible(false)}>
          <Pressable style={styles.addSheet} onPress={() => {}}>
            <View style={styles.sheetHandle} />
            <Text style={styles.sheetTitle}>Add to project</Text>
            <View style={styles.addOptions}>
              {(["Video", "Audio", "Text", "Shape"] as LayerKind[]).map(kind => (
                <Pressable key={kind} onPress={() => addLayer(kind)} style={styles.addOption}>
                  <Text style={styles.addOptionIcon}>
                    {kind === "Audio" ? "♫" : kind === "Text" ? "T" : kind === "Shape" ? "◇" : "▣"}
                  </Text>
                  <Text style={styles.addOptionLabel}>{kind}</Text>
                </Pressable>
              ))}
            </View>
          </Pressable>
        </Pressable>
      </Modal>

      <Modal transparent animationType="fade" visible={dialog !== null} onRequestClose={() => setDialog(null)}>
        <Pressable style={styles.modalBackdrop} onPress={() => setDialog(null)}>
          <View style={styles.dialog}>
            <Text style={styles.sheetTitle}>{dialog === "settings" ? "Editor settings" : "Export composition"}</Text>
            <Text style={styles.dialogText}>
              {dialog === "settings"
                ? "Editor preferences will be connected after the workspace and engine interfaces are established."
                : "Export will be connected to the native rendering engine. Export is not available in this UI milestone."}
            </Text>
            <Pressable style={styles.closeButton} onPress={() => setDialog(null)}>
              <Text style={styles.closeButtonText}>Close</Text>
            </Pressable>
          </View>
        </Pressable>
      </Modal>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safeArea: { flex: 1, backgroundColor: C.background },
  root: { flex: 1, backgroundColor: C.background },
  header: { height: 60, paddingHorizontal: 8, flexDirection: "row", alignItems: "center", borderBottomWidth: 1, borderBottomColor: "#242427", gap: 3 },
  toolButton: { height: 46, alignItems: "center", justifyContent: "center", borderRadius: 9 },
  accentButton: { backgroundColor: C.accent, borderRadius: 12 },
  projectTitleWrap: { flex: 1, justifyContent: "center", minWidth: 0, paddingHorizontal: 6 },
  projectTitle: { color: C.text, fontSize: 20, fontWeight: "500" },
  titleUnderline: { height: 1, backgroundColor: "#343438", marginTop: 5 },
  preview: { width: "100%", paddingHorizontal: 12, paddingVertical: 8 },
  previewCanvas: { flex: 1, backgroundColor: "#000000", alignItems: "center", justifyContent: "center" },
  previewPlaceholder: { color: "#DDDDDD", fontSize: 14 },
  transport: { height: 66, flexDirection: "row", alignItems: "center", justifyContent: "space-around", paddingHorizontal: 1, borderTopWidth: 1, borderBottomWidth: 1, borderColor: "#222225" },
  fitButton: { borderWidth: 2, borderColor: C.text, borderRadius: 7, paddingHorizontal: 6, paddingVertical: 2 },
  fitText: { color: C.text, fontSize: 11, fontWeight: "700" },
  timeline: { flex: 1, minHeight: 180, overflow: "hidden", backgroundColor: C.background },
  playhead: { position: "absolute", top: 0, bottom: 0, left: "50%", width: 2, alignItems: "center", zIndex: 1 },
  playheadLine: { width: 2, flex: 1, backgroundColor: "#F5F5F5" },
  timeReadout: { position: "absolute", top: 34, left: 0, right: 0, alignItems: "center", zIndex: 2 },
  timecode: { color: "#FFFFFF", backgroundColor: "#29292D", overflow: "hidden", borderRadius: 5, paddingHorizontal: 7, paddingVertical: 1, fontSize: 18, fontWeight: "700", fontVariant: ["tabular-nums"], letterSpacing: 0.4 },
  ruler: { height: 31, marginTop: 82, flexDirection: "row", justifyContent: "space-around", borderBottomWidth: 1, borderColor: "#242427", paddingHorizontal: 12 },
  rulerMark: { alignItems: "center", flex: 1 },
  rulerTick: { width: 1, height: 5, backgroundColor: "#5B5B60" },
  rulerTickMajor: { height: 10, backgroundColor: "#A2A2A7" },
  rulerLabel: { color: C.muted, fontSize: 9, marginTop: 2 },
  trackScroll: { flex: 1 },
  trackContent: { paddingTop: 8, paddingBottom: 100 },
  layerRow: { height: 54, flexDirection: "row", alignItems: "center", borderBottomWidth: 1, borderColor: "#26262A", paddingHorizontal: 12 },
  layerRowSelected: { backgroundColor: "#1B2522" },
  layerLabel: { width: 108, flexDirection: "row", alignItems: "center", gap: 7 },
  layerDot: { width: 7, height: 7, borderRadius: 4 },
  layerName: { color: "#C9C9CD", fontSize: 11, flex: 1 },
  layerClip: { height: 34, minWidth: 100, borderWidth: 1, borderRadius: 5, justifyContent: "center", paddingHorizontal: 10, flex: 1 },
  layerClipText: { color: "#E5E5E7", fontSize: 11, fontWeight: "600" },
  floatingAdd: { position: "absolute", right: 18, bottom: 24, width: 88, height: 88, borderRadius: 44, backgroundColor: C.accent, alignItems: "center", justifyContent: "center", zIndex: 5, elevation: 6, shadowColor: "#000", shadowOpacity: 0.35, shadowRadius: 8, shadowOffset: { width: 0, height: 3 } },
  floatingAddText: { color: "#06261C", fontSize: 54, lineHeight: 60, fontWeight: "300", marginTop: -4 },
  modalBackdrop: { flex: 1, backgroundColor: "rgba(0,0,0,0.62)", justifyContent: "flex-end" },
  addSheet: { backgroundColor: C.surface, paddingHorizontal: 22, paddingTop: 12, paddingBottom: Platform.OS === "ios" ? 36 : 26, borderTopLeftRadius: 20, borderTopRightRadius: 20, borderTopWidth: 1, borderColor: "#3A3A40" },
  sheetHandle: { width: 38, height: 4, borderRadius: 3, backgroundColor: "#66666D", alignSelf: "center", marginBottom: 18 },
  sheetTitle: { color: C.text, fontSize: 18, fontWeight: "700", marginBottom: 18 },
  addOptions: { flexDirection: "row", gap: 12 },
  addOption: { flex: 1, minHeight: 94, borderRadius: 12, backgroundColor: "#2B2B30", alignItems: "center", justifyContent: "center", gap: 8 },
  addOptionIcon: { color: C.accent, fontSize: 27, fontWeight: "600" },
  addOptionLabel: { color: C.text, fontSize: 12, fontWeight: "600" },
  dialog: { marginHorizontal: 24, backgroundColor: C.surface, borderRadius: 16, padding: 22, borderWidth: 1, borderColor: "#39393F" },
  dialogText: { color: "#B5B5BC", fontSize: 13, lineHeight: 20, marginBottom: 22 },
  closeButton: { height: 44, borderRadius: 9, backgroundColor: C.accent, alignItems: "center", justifyContent: "center" },
  closeButtonText: { color: "#06261C", fontSize: 14, fontWeight: "700" }
});