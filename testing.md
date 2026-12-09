# Gzip testing

The first Sunstorm package installed on Solaris 7 in an emulated
SPARCstation 4. The installed executable reported gzip 1.15, resolved
its libraries with `ldd -r`, and compressed and decompressed a file
without changing its contents.

Run the file round-trip check in a writable directory.

```sh
echo 'compression test' > plain
/opt/sst/bin/gzip -c plain > plain.gz
/opt/sst/bin/gzip -dc plain.gz > roundtrip
cmp plain roundtrip
```

## File replacement

On the Solaris 7 baseline, invoking `gzip` on a named file without
`-c` reports `Operation not supported` when setting the output
timestamps. In the test, gzip wrote the compressed file and removed
the input despite reporting an error. Use the stream-based commands
above to keep the input file.
