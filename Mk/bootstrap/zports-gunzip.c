/*
 * zedBSD-ports
 * Copyright (C) 2026 Awe Morris
 *
 * SPDX-License-Identifier: Zlib
 */

/*
 * zports-gunzip: expand a gzip file (RFC 1952) from the standard input to
 * the standard output.
 *
 * The base system has no gzip, but it has an inflater: libz-compat, whose
 * interface is <compat/zlib/zlib.h>.  That library reads raw deflate and
 * the zlib wrapper, not the gzip one, so the gzip header and trailer are
 * read here and the members' data is given to it as raw deflate.  Every
 * member of the file is expanded, and its CRC-32 and length are checked.
 *
 * Built by Mk/scripts/extract.sh:
 *	cc -O2 -I/usr/include/compat/zlib -o zports-gunzip zports-gunzip.c -L/lib -l:libz-compat.so
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <zlib.h>

#define BUFFER_SIZE 65536

static unsigned char input[BUFFER_SIZE];
static unsigned char output[BUFFER_SIZE];
static size_t input_length;
static size_t input_position;

/* Stops with a message. */
static void
fail(const char *message)
{
	fprintf(stderr, "zports-gunzip: %s\n", message);
	exit(1);
}

/* Refills the input buffer; returns 0 at the end of the input. */
static int
refill(void)
{
	input_length = fread(input, 1, sizeof(input), stdin);
	input_position = 0;
	if (ferror(stdin))
		fail("read error");
	return input_length != 0;
}

/* Reads one byte; -1 at the end of the input. */
static int
next_byte(void)
{
	if (input_position == input_length && !refill())
		return -1;
	return input[input_position++];
}

/* Reads one byte that must be there. */
static unsigned int
need_byte(void)
{
	int byte;

	byte = next_byte();
	if (byte < 0)
		fail("truncated gzip header or trailer");
	return (unsigned int)byte;
}

/* Reads a little-endian 32-bit value. */
static unsigned long
need_u32(void)
{
	unsigned long value;
	int i;

	value = 0;
	for (i = 0; i < 4; i++)
		value |= (unsigned long)need_byte() << (8 * i);
	return value;
}

/* Skips a NUL-terminated field. */
static void
skip_string(void)
{
	while (need_byte() != 0)
		;
}

/* Reads one member's header; returns 0 at the end of the input. */
static int
read_header(void)
{
	unsigned int flags;
	unsigned int extra;
	int first;
	int i;

	first = next_byte();
	if (first < 0)
		return 0;
	if (first != 0x1f || need_byte() != 0x8b)
		fail("not in gzip format");
	if (need_byte() != 8)
		fail("unknown compression method");
	flags = need_byte();
	if (flags & 0xe0)
		fail("reserved flags set");
	for (i = 0; i < 6; i++)
		(void)need_byte();
	if (flags & 0x04) {
		extra = need_byte();
		extra |= need_byte() << 8;
		while (extra-- > 0)
			(void)need_byte();
	}
	if (flags & 0x08)
		skip_string();
	if (flags & 0x10)
		skip_string();
	if (flags & 0x02) {
		(void)need_byte();
		(void)need_byte();
	}
	return 1;
}

/* Expands one member's deflate data, then checks its trailer. */
static void
expand_member(void)
{
	z_stream stream;
	unsigned long crc;
	unsigned long length;
	size_t produced;
	int result;

	memset(&stream, 0, sizeof(stream));
	if (inflateInit2(&stream, -15) != Z_OK)
		fail("cannot start the inflater");
	crc = crc32(0L, Z_NULL, 0);
	length = 0;
	do {
		if (input_position == input_length && !refill())
			fail("truncated deflate data");
		stream.next_in = input + input_position;
		stream.avail_in = (uInt)(input_length - input_position);
		do {
			stream.next_out = output;
			stream.avail_out = sizeof(output);
			result = inflate(&stream, Z_NO_FLUSH);
			if (result != Z_OK && result != Z_STREAM_END && result != Z_BUF_ERROR)
				fail("corrupt deflate data");
			produced = sizeof(output) - stream.avail_out;
			if (produced > 0) {
				if (fwrite(output, 1, produced, stdout) != produced)
					fail("write error");
				crc = crc32(crc, output, (uInt)produced);
				length += produced;
			}
		} while (stream.avail_out == 0 && result != Z_STREAM_END);
		input_position = input_length - stream.avail_in;
	} while (result != Z_STREAM_END);
	inflateEnd(&stream);
	if (need_u32() != (crc & 0xffffffffUL))
		fail("CRC-32 mismatch");
	if (need_u32() != (length & 0xffffffffUL))
		fail("length mismatch");
}

int
main(void)
{
	int members;

	members = 0;
	while (read_header()) {
		expand_member();
		members++;
	}
	if (members == 0)
		fail("empty input");
	if (fflush(stdout) != 0)
		fail("write error");
	return 0;
}
