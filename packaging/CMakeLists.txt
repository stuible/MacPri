option(MAKEPRI_PACK_NUGET "Install files used to build the MakePri NuGet package" FALSE)

if(MAKEPRI_PACK_NUGET)
    add_subdirectory(nuget)
endif()
