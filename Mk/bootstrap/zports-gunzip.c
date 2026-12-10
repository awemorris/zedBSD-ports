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
 * the zlib wrapper, not the gzip one, and it takes all the input it is
 * given (it decodes a stream once the stream is whole, and does not hand
 * back the bytes after the stream's end).  So the whole file is read, the
 * gzip header is read here, the deflate data between it and the 8-byte
 * trailer is given to libz-compat as raw deflate, and the trailer's CRC-32
 * and length are checked.  A file of one member is what a release archive
 * is; a file of several members fails the check.
 *
 * Built by Mk/scripts/extract.sh:
 *	cc -O2 -I/usr/include/compat/zlib -o zports-gunzip zports-gunzip.c -L/lib -l:libz-compat.so
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <zlib.h>

#define OUTPUT_SIZE 65536

static unsigned char output[OUTPUT_SIZE];

/* Stops with a message. */
static void
fail(const char *message)
{
	fprintf(stderr, "zports-gunzip: %s\n", message);
	exit(1);
}

/* Reads the whole standard input; returns its length. */
static unsigned char *
read_all(size_t *length)
{
	unsigned char *data;
	unsigned char *grown;
	size_t size;
	size_t used;
	size_t got;

	size = 1 << 20;
	used = 0;
	data = malloc(size);
	if (data == NULL)
		fail("out of memory");
	for (;;) {
		if (used == size) {
			if (size > ((size_t)-1) / 2)
				fail("input too large");
			grown = realloc(data, size * 2);
			if (grown == NULL)
				fail("out of memory");
			data = grown;
			size *= 2;
		}
		got = fread(data + used, 1, size - used, stdin);
		used += got;
		if (got == 0) {
			if (ferror(stdin))
				fail("read error");
			break;
		}
	}
	*length = used;
	return data;
}

/* Reads a little-endian 32-bit value. */
static unsigned long
u32_at(const unsigned char *bytes)
{
	return (unsigned long)bytes[0] | (unsigned long)bytes[1] << 8 |
	    (unsigned long)bytes[2] << 16 | (unsigned long)bytes[3] << 24;
}

/* Returns the offset of the deflate data after the header. */
static size_t
skip_header(const unsigned char *data, size_t length)
{
	size_t position;
	size_t extra;
	unsigned int flags;

	if (length < 18 || data[0] != 0x1f || data[1] != 0x8b)
		fail("not in gzip format");
	if (data[2] != 8)
		fail("unknown compression method");
	flags = data[3];
	if (flags & 0xe0)
		fail("reserved flags set");
	position = 10;
	if (flags & 0x04) {
		if (position + 2 > length)
			fail("truncated header");
		extra = (size_t)data[position] | (size_t)data[position + 1] << 8;
		position += 2 + extra;
	}
	if (flags & 0x08) {
		while (position < length && data[position] != 0)
			position++;
		position++;
	}
	if (flags & 0x10) {
		while (position < length && data[position] != 0)
			position++;
		position++;
	}
	if (flags & 0x02)
		position += 2;
	if (position + 8 > length)
		fail("truncated header");
	return position;
}

int
main(void)
{
	unsigned char *data;
	size_t length;
	size_t start;
	size_t produced;
	z_stream stream;
	unsigned long crc;
	unsigned long total;
	int result;

	data = read_all(&length);
	start = skip_header(data, length);

	memset(&stream, 0, sizeof(stream));
	if (inflateInit2(&stream, -15) != Z_OK)
		fail("cannot start the inflater");
	stream.next_in = data + start;
	stream.avail_in = (uInt)(length - 8 - start);
	if ((size_t)stream.avail_in != length - 8 - start)
		fail("input too large");
	crc = crc32(0L, Z_NULL, 0);
	total = 0;
	do {
		stream.next_out = output;
		stream.avail_out = sizeof(output);
		result = inflate(&stream, Z_NO_FLUSH);
		if (result != Z_OK && result != Z_STREAM_END)
			fail("corrupt deflate data");
		produced = sizeof(output) - stream.avail_out;
		if (produced > 0) {
			if (fwrite(output, 1, produced, stdout) != produced)
				fail("write error");
			crc = crc32(crc, output, (uInt)produced);
			total += produced;
		}
	} while (result != Z_STREAM_END);
	inflateEnd(&stream);

	if (u32_at(data + length - 8) != (crc & 0xffffffffUL))
		fail("CRC-32 mismatch (or more than one gzip member)");
	if (u32_at(data + length - 4) != (total & 0xffffffffUL))
		fail("length mismatch");
	if (fflush(stdout) != 0)
		fail("write error");
	free(data);
	return 0;
}
