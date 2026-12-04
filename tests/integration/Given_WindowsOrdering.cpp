// Behaviour of the official Windows tool that the stored samples do not cover. These tests check
// the built tool's own dump, because there is no Windows host here to capture samples from.
#include "StdAfx.h"

#include <cstdlib>
#include <fstream>
#include <iterator>
#include <string>

#include "IntegrationTest.h"

using MakePri::Tests::g_integrationConfiguration;
using MakePri::Tests::IntegrationTest;

class Given_WindowsOrdering : public IntegrationTest
{};

namespace
{

void Run(const std::string& arguments)
{
    const std::string command = "\"" + g_integrationConfiguration.makePriUnderTest.string() + "\" " + arguments + " > /dev/null";
    ASSERT_EQ(std::system(command.c_str()), 0) << command;
}

void IndexAndDump(const std::initializer_list<const char*> files, std::string* const dump)
{
    std::filesystem::create_directories("project");
    for (const char* const file : files)
    {
        std::ofstream(std::filesystem::path("project") / file) << file;
    }
    Run("createconfig -cf priconfig.xml -dq en-US -pv 10.0.0 -o");
    Run("new -pr project -cf priconfig.xml -in Application -of resources.pri -o");
    Run("dump -if resources.pri -of dump.xml -dt Detailed -o");
    std::ifstream stream("dump.xml", std::ios::binary);
    dump->assign(std::istreambuf_iterator<char>(stream), std::istreambuf_iterator<char>());
}

int ResourceIndex(const std::string& dump, const std::string& name)
{
    const std::string marker = "<NamedResource name=\"" + name + "\" index=\"";
    const std::size_t position = dump.find(marker);
    return position == std::string::npos ? -1 : std::atoi(dump.c_str() + position + marker.size());
}

} // namespace

TEST_F(Given_WindowsOrdering, When_NamesDifferInCase_ItemsFollowNtfsListingOrder)
{
    std::string dump;
    ASSERT_NO_FATAL_FAILURE(IndexAndDump({"_last.txt", "Zebra.txt", "apple.txt"}, &dump));

    // NTFS compares upper-cased names, so '_' sorts after every letter.
    EXPECT_EQ(ResourceIndex(dump, "apple.txt"), 0);
    EXPECT_EQ(ResourceIndex(dump, "Zebra.txt"), 1);
    EXPECT_EQ(ResourceIndex(dump, "_last.txt"), 2);
}

TEST_F(Given_WindowsOrdering, When_FileNameHasAlternateForm_ValueIsUpperCase)
{
    std::string dump;
    ASSERT_NO_FATAL_FAILURE(IndexAndDump({"Icon.png", "Icon.targetsize-16_altform-lightunplated.png"}, &dump));

    EXPECT_NE(dump.find("name=\"AlternateForm\" value=\"LIGHTUNPLATED\""), std::string::npos) << dump;
    EXPECT_EQ(dump.find("value=\"lightunplated\""), std::string::npos) << dump;
}
