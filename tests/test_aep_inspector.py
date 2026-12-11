import unittest

from tools.aep_inspector import Limits, ParseError, inspect_bytes


def chunk(chunk_id: bytes, payload: bytes) -> bytes:
    body = chunk_id + len(payload).to_bytes(4, "big") + payload
    return body + (b"\x00" if len(payload) & 1 else b"")


def rifx(*chunks: bytes, trailing: bytes = b"") -> bytes:
    body = b"Egg!" + b"".join(chunks)
    return b"RIFX" + len(body).to_bytes(4, "big") + body + trailing


class AepInspectorTests(unittest.TestCase):
    def test_valid_top_level_chunks_and_list_type(self):
        result = inspect_bytes(rifx(chunk(b"LIST", b"Layr"), chunk(b"Utf8", b"Hello")))
        self.assertEqual(result["container"]["form_type"], "Egg!")
        self.assertEqual(result["summary"]["top_level_chunk_count"], 2)
        self.assertEqual(result["chunks"][0]["list_type"], "Layr")
        self.assertEqual(result["chunks"][1]["utf8"], "Hello")

    def test_odd_sized_chunk_padding(self):
        result = inspect_bytes(rifx(chunk(b"test", b"x"), chunk(b"test", b"yz")))
        self.assertEqual(result["summary"]["top_level_chunk_count"], 2)

    def test_recognizes_trailing_xmp_packet(self):
        xmp = b'<?xpacket begin="x"?>metadata<?xpacket end="w"?>'
        result = inspect_bytes(rifx(chunk(b"head", b"abcd"), trailing=xmp))
        self.assertEqual(result["trailing_region"]["kind"], "xmp-packet")

    def test_rejects_bad_signature(self):
        with self.assertRaises(ParseError):
            inspect_bytes(b"NOPE" + b"\x00" * 20)

    def test_rejects_declared_extent_past_eof(self):
        with self.assertRaises(ParseError):
            inspect_bytes(b"RIFX" + (100).to_bytes(4, "big") + b"Egg!")

    def test_rejects_truncated_chunk_header(self):
        with self.assertRaises(ParseError):
            inspect_bytes(rifx(b"abc"))

    def test_rejects_chunk_length_outside_form(self):
        malformed = b"RIFX" + (12).to_bytes(4, "big") + b"Egg!" + b"test" + (100).to_bytes(4, "big")
        with self.assertRaises(ParseError):
            inspect_bytes(malformed)

    def test_rejects_missing_odd_padding(self):
        malformed = b"RIFX" + (13).to_bytes(4, "big") + b"Egg!" + b"test" + (1).to_bytes(4, "big") + b"x"
        with self.assertRaises(ParseError):
            inspect_bytes(malformed)

    def test_enforces_file_limit(self):
        with self.assertRaises(ParseError):
            inspect_bytes(rifx(chunk(b"head", b"abcd")), Limits(max_file_bytes=8))


if __name__ == "__main__":
    unittest.main()
