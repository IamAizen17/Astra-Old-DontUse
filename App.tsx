import React, { useMemo, useState } from "react";
import { Modal, Platform, Pressable, ScrollView, StatusBar, StyleSheet, Text, View, useWindowDimensions } from "react-native";
import { SafeAreaView } from "react-native-safe-area-context";

type Kind = "Video" | "Audio" | "Text" | "Shape";
type Layer = { id: number; name: string; kind: Kind; color: string };
const C = { bg: "#101012", panel: "#202024", line: "#303034", text: "#F4F4F5", muted: "#77777D", mint: "#00E6A0" };

function Glyph({ value, size = 27, color = C.text }: { value: string; size?: number; color?: string }) {
  return <Text style={{ color, fontSize: size, lineHeight: size + 3 }}>{value}</Text>;
}
function Tool({ label, children, onPress, disabled = false, mint = false, width = 42 }: { label: string; children: React.ReactNode; onPress: () => void; disabled?: boolean; mint?: boolean; width?: number }) {
  return <Pressable accessibilityRole="button" accessibilityLabel={label} disabled={disabled} onPress={onPress} style={({ pressed }) => [s.tool, { width, opacity: disabled ? 0.32 : pressed ? 0.65 : 1 }, mint && s.mintTool]}>{children}</Pressable>;
}

export default function App() {
  const { height, width } = useWindowDimensions();
  const [playing, setPlaying] = useState(false);
  const [locked, setLocked] = useState(false);
  const [fit, setFit] = useState(true);
  const [addOpen, setAddOpen] = useState(false);
  const [dialog, setDialog] = useState<"settings" | "export" | null>(null);
  const [layers, setLayers] = useState<Layer[]>([]);
  const [selected, setSelected] = useState<number | null>(null);
  const [frame, setFrame] = useState(0);
  const previewHeight = Math.max(220, Math.min(height * 0.43, width * 0.98, 560));
  const timecode = useMemo(() => {
    const seconds = Math.floor(frame / 30);
    const parts = [Math.floor(seconds / 3600), Math.floor((seconds % 3600) / 60), seconds % 60, frame % 30];
    return parts.map((n) => String(n).padStart(2, "0")).join(":");
  }, [frame]);

  const addLayer = (kind: Kind) => {
    const id = Date.now();
    const colors: Record<Kind, string> = { Video: "#287B68", Audio: "#477B9E", Text: "#8B6BC2", Shape: "#B47C42" };
    const item = { id, name: kind + " Layer", kind, color: colors[kind] };
    setLayers((old) => [item, ...old]);
    setSelected(id);
    setAddOpen(false);
  };

  return <SafeAreaView style={s.safe} edges={["top", "left", "right"]}>
    <StatusBar barStyle="light-content" backgroundColor={C.bg} />
    <View style={s.root}>
      <View style={s.header}>
        <Tool label="Back" onPress={() => {}} width={38}><Glyph value="‹" size={36} /></Tool>
        <View style={s.titleWrap}><Text numberOfLines={1} style={s.title}>New Project</Text><View style={s.underline} /></View>
        <Tool label="Lock project" onPress={() => setLocked(!locked)}><Glyph value={locked ? "▣" : "♙"} color={locked ? C.mint : C.text} /></Tool>
        <Tool label="Editor settings" onPress={() => setDialog("settings")}><Glyph value="⚙" size={29} /></Tool>
        <Tool label="Export" onPress={() => setDialog("export")} mint width={48}><Glyph value="↗" size={29} color="#06261C" /></Tool>
      </View>
      <View style={[s.preview, { height: previewHeight }]}>
        <View style={s.canvas}>
          {layers.length > 0 && <Text style={s.previewLabel}>{layers.find(x => x.id === selected)?.name || "Composition"}</Text>}
        </View>
      </View>
      <View style={s.transport}>
        <Tool label="Undo" disabled onPress={() => {}}><Glyph value="↶" color={C.muted} size={29} /></Tool>
        <Tool label="Redo" disabled onPress={() => {}}><Glyph value="↷" color={C.muted} size={29} /></Tool>
        <Tool label="Preview fit" onPress={() => setFit(!fit)} width={50}><View style={s.fit}><Text style={s.fitText}>{fit ? "Full" : "Fit"}</Text></View></Tool>
        <Tool label="Previous frame" onPress={() => setFrame(Math.max(0, frame - 1))}><Glyph value="|‹" size={27} /></Tool>
        <Tool label={playing ? "Pause" : "Play"} onPress={() => setPlaying(!playing)}><Glyph value={playing ? "Ⅱ" : "▶"} size={29} /></Tool>
        <Tool label="Next frame" onPress={() => setFrame(frame + 1)}><Glyph value="›|" size={27} /></Tool>
        <Tool label="Fit timeline" onPress={() => setFrame(0)}><Glyph value="[ ]" size={25} /></Tool>
        <Tool label="Add layer" onPress={() => setAddOpen(true)}><Glyph value="▢＋" size={25} /></Tool>
        <Tool label="Fullscreen preview" onPress={() => setFit(true)}><Glyph value="□" size={27} /></Tool>
      </View>
      <View style={s.timeline}>
        <View style={s.readout}><Text style={s.timecode}>{timecode}</Text></View>
        <View style={s.ruler}>{Array.from({ length: 9 }, (_, i) => <View key={i} style={s.rulerMark}><View style={[s.tick, i % 2 === 0 && s.majorTick]} /><Text style={s.rulerText}>{i === 0 ? "00:00" : "00:" + String(i * 5).padStart(2, "0")}</Text></View>)}</View>
        <ScrollView style={s.tracks} contentContainerStyle={s.trackContent}>
          {layers.length === 0 ? <View style={s.empty}><Text style={s.emptyTitle}>Your timeline is empty</Text><Text style={s.emptyText}>Add media, audio, text or a shape to begin.</Text></View> : layers.map(layer => <Pressable key={layer.id} onPress={() => setSelected(layer.id)} style={[s.layerRow, selected === layer.id && s.selectedRow]}><View style={s.layerName}><View style={[s.dot, { backgroundColor: layer.color }]} /><Text numberOfLines={1} style={s.layerText}>{layer.name}</Text></View><View style={[s.clip, { borderColor: layer.color, backgroundColor: layer.color + "26" }]}><Text style={s.clipText}>{layer.kind}</Text></View></Pressable>)}
        </ScrollView>
        <View pointerEvents="none" style={s.playhead}><View style={s.playheadLine} /></View>
        <Pressable accessibilityRole="button" accessibilityLabel="Add layer or media" onPress={() => setAddOpen(true)} style={s.addFab}><Text style={s.fabText}>＋</Text></Pressable>
      </View>
    </View>
    <Modal transparent animationType="slide" visible={addOpen} onRequestClose={() => setAddOpen(false)}>
      <Pressable style={s.backdrop} onPress={() => setAddOpen(false)}><Pressable style={s.sheet} onPress={() => {}}>
        <View style={s.handle} /><Text style={s.sheetTitle}>Add to project</Text>
        <View style={s.addGrid}>{(["Video", "Audio", "Text", "Shape"] as Kind[]).map(kind => <Pressable key={kind} onPress={() => addLayer(kind)} style={s.addOption}><Text style={s.addIcon}>{kind === "Audio" ? "♫" : kind === "Text" ? "T" : kind === "Shape" ? "◇" : "▣"}</Text><Text style={s.addLabel}>{kind}</Text></Pressable>)}</View>
      </Pressable></Pressable>
    </Modal>
    <Modal transparent animationType="fade" visible={dialog !== null} onRequestClose={() => setDialog(null)}>
      <Pressable style={[s.backdrop, { justifyContent: "center", padding: 24 }]} onPress={() => setDialog(null)}><View style={s.dialog}><Text style={s.sheetTitle}>{dialog === "settings" ? "Editor settings" : "Export composition"}</Text><Text style={s.dialogText}>{dialog === "settings" ? "Workspace settings will be connected in a later implementation phase." : "Export will be connected to the shared rendering engine. This UI prototype does not export video."}</Text><Pressable style={s.closeButton} onPress={() => setDialog(null)}><Text style={s.closeText}>Close</Text></Pressable></View></Pressable>
    </Modal>
  </SafeAreaView>;
}

const s = StyleSheet.create({
  safe: { flex: 1, backgroundColor: C.bg }, root: { flex: 1, backgroundColor: C.bg },
  header: { height: 60, paddingHorizontal: 8, flexDirection: "row", alignItems: "center", borderBottomWidth: 1, borderBottomColor: "#242427", gap: 3 },
  tool: { height: 46, alignItems: "center", justifyContent: "center", borderRadius: 9 }, mintTool: { backgroundColor: C.mint, borderRadius: 12 },
  titleWrap: { flex: 1, justifyContent: "center", minWidth: 0, paddingHorizontal: 6 }, title: { color: C.text, fontSize: 20, fontWeight: "500" }, underline: { height: 1, backgroundColor: "#343438", marginTop: 5 },
  preview: { width: "100%", paddingHorizontal: 12, paddingVertical: 8 }, canvas: { flex: 1, backgroundColor: "#000", alignItems: "center", justifyContent: "center" }, previewLabel: { color: "#DDD", fontSize: 14 },
  transport: { height: 66, flexDirection: "row", alignItems: "center", justifyContent: "space-around", paddingHorizontal: 2, borderTopWidth: 1, borderBottomWidth: 1, borderColor: "#222225" },
  fit: { borderWidth: 2, borderColor: C.text, borderRadius: 7, paddingHorizontal: 7, paddingVertical: 2 }, fitText: { color: C.text, fontSize: 12, fontWeight: "700" },
  timeline: { flex: 1, minHeight: 180, overflow: "hidden", backgroundColor: C.bg }, readout: { height: 46, alignItems: "center", justifyContent: "center", zIndex: 2 }, timecode: { color: "#FFF", backgroundColor: "#29292D", overflow: "hidden", borderRadius: 5, paddingHorizontal: 7, paddingVertical: 1, fontSize: 18, fontWeight: "700", fontVariant: ["tabular-nums"] },
  ruler: { height: 31, flexDirection: "row", justifyContent: "space-around", borderBottomWidth: 1, borderColor: "#242427", paddingHorizontal: 12 }, rulerMark: { alignItems: "center", flex: 1 }, tick: { width: 1, height: 5, backgroundColor: "#5B5B60" }, majorTick: { height: 10, backgroundColor: "#A2A2A7" }, rulerText: { color: C.muted, fontSize: 9, marginTop: 2 },
  tracks: { flex: 1 }, trackContent: { paddingTop: 14, paddingBottom: 100 }, empty: { paddingTop: 24, alignItems: "center", gap: 6 }, emptyTitle: { color: C.muted, fontSize: 13, fontWeight: "600" }, emptyText: { color: "#55555A", fontSize: 11, textAlign: "center", paddingHorizontal: 24 },
  layerRow: { height: 54, flexDirection: "row", alignItems: "center", borderBottomWidth: 1, borderColor: "#26262A", paddingHorizontal: 12 }, selectedRow: { backgroundColor: "#1B2522" }, layerName: { width: 108, flexDirection: "row", alignItems: "center", gap: 7 }, dot: { width: 7, height: 7, borderRadius: 4 }, layerText: { color: "#C9C9CD", fontSize: 11, flex: 1 }, clip: { height: 34, minWidth: 100, borderWidth: 1, borderRadius: 5, justifyContent: "center", paddingHorizontal: 10, flex: 1 }, clipText: { color: "#E5E5E7", fontSize: 11, fontWeight: "600" },
  playhead: { position: "absolute", top: 0, bottom: 0, left: "50%", width: 2, alignItems: "center", zIndex: 3 }, playheadLine: { width: 2, flex: 1, backgroundColor: "#F5F5F5" }, addFab: { position: "absolute", right: 18, bottom: 24, width: 88, height: 88, borderRadius: 44, backgroundColor: C.mint, alignItems: "center", justifyContent: "center", zIndex: 5, elevation: 6 }, fabText: { color: "#06261C", fontSize: 54, lineHeight: 60, fontWeight: "300", marginTop: -4 },
  backdrop: { flex: 1, backgroundColor: "rgba(0,0,0,0.62)", justifyContent: "flex-end" }, sheet: { backgroundColor: C.panel, paddingHorizontal: 22, paddingTop: 12, paddingBottom: Platform.OS === "ios" ? 36 : 26, borderTopLeftRadius: 20, borderTopRightRadius: 20, borderTopWidth: 1, borderColor: "#3A3A40" }, handle: { width: 38, height: 4, borderRadius: 3, backgroundColor: "#66666D", alignSelf: "center", marginBottom: 18 }, sheetTitle: { color: C.text, fontSize: 18, fontWeight: "700", marginBottom: 18 }, addGrid: { flexDirection: "row", gap: 12 }, addOption: { flex: 1, minHeight: 94, borderRadius: 12, backgroundColor: "#2B2B30", alignItems: "center", justifyContent: "center", gap: 8 }, addIcon: { color: C.mint, fontSize: 27, fontWeight: "600" }, addLabel: { color: C.text, fontSize: 12, fontWeight: "600" },
  dialog: { backgroundColor: C.panel, borderRadius: 16, padding: 22, borderWidth: 1, borderColor: "#39393F" }, dialogText: { color: "#B5B5BC", fontSize: 13, lineHeight: 20, marginBottom: 22 }, closeButton: { height: 44, borderRadius: 9, backgroundColor: C.mint, alignItems: "center", justifyContent: "center" }, closeText: { color: "#06261C", fontSize: 14, fontWeight: "700" }
});