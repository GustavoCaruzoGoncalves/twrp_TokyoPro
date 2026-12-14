// Level 9.3 — host unit test for Sanitize_Cmd_Path / Is_Regular_File semantics.
// Build: g++ -std=c++17 -O2 -o out/test_sanitize_cmd_path test_sanitize_cmd_path.cpp
// No TWRP/AOSP deps — mirrors the recovery helpers.

#include <cstdio>
#include <cstring>
#include <string>
#include <sys/stat.h>
#include <unistd.h>
#include <fstream>
#include <iostream>

static std::string Trim(const std::string& s) {
	size_t b = 0;
	while (b < s.size() && (s[b] == ' ' || s[b] == '\t'))
		++b;
	size_t e = s.size();
	while (e > b && (s[e - 1] == ' ' || s[e - 1] == '\t'))
		--e;
	return s.substr(b, e - b);
}

static std::string Sanitize_Cmd_Path(const std::string& raw) {
	std::string s = raw;
	size_t line_end = s.find_first_of("\r\n");
	if (line_end != std::string::npos)
		s.resize(line_end);
	return Trim(s);
}

static bool Is_Regular_File(const std::string& path) {
	struct stat st;
	return !path.empty() && stat(path.c_str(), &st) == 0 && S_ISREG(st.st_mode);
}

static int g_fail = 0;
static void expect(bool cond, const char* msg) {
	if (cond)
		std::cout << "  PASS  " << msg << "\n";
	else {
		std::cout << "  FAIL  " << msg << "\n";
		++g_fail;
	}
}

int main() {
	const std::string base = "/tmp/l93_km_frag.xml";
	{
		std::ofstream o(base);
		o << "<manifest/>\n";
	}

	std::cout << "== C++ Sanitize_Cmd_Path ==\n";
	expect(Sanitize_Cmd_Path(base + "\n") == base, "LF");
	expect(Sanitize_Cmd_Path(base + "\r\n") == base, "CRLF");
	expect(Sanitize_Cmd_Path("  " + base + " \n") == base, "whitespace+LF");
	expect(Sanitize_Cmd_Path("").empty(), "empty");
	expect(Sanitize_Cmd_Path(base + "\nother\n") == base, "first line only");

	std::cout << "== C++ Is_Regular_File ==\n";
	expect(Is_Regular_File(base), "valid file");
	expect(!Is_Regular_File(base + "\n"), "file+LF rejected (L9.2)");
	expect(!Is_Regular_File(""), "empty rejected");
	expect(!Is_Regular_File("/tmp/l93_does_not_exist_zz.xml"), "missing");
	expect(!Is_Regular_File("/tmp"), "directory rejected");

	unlink(base.c_str());
	if (g_fail) {
		std::cout << "RESULT: FAIL (" << g_fail << ")\n";
		return 1;
	}
	std::cout << "RESULT: PASS\n";
	return 0;
}
