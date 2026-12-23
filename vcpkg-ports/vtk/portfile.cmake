# Overlay port of vcpkg's vtk: VTK 9.7.2 with Qt6 GUI support and the
# vtk-dicom remote module (GDCM-backed reading of compressed DICOM).
# The official registry port lags behind (9.3.0) and has no dicom feature.
#
# NOTE: with the dicom feature, VTK's vtk_fetch_module() clones vtk-dicom
# from GitHub at configure time, so git and network access are required.

# REF must be a commit SHA, not a tag name (vcpkg_from_git requirement).
# This is the commit that the annotated tag v9.7.2 points to.
vcpkg_from_git(
    OUT_SOURCE_PATH SOURCE_PATH
    URL https://github.com/Kitware/VTK
    REF 0558d4d4e4bc86c4b4bf7af2f2488011a4de9e0f
)

# Transitive closure of the modules used by body-snitches (union of the old
# .pro LIBS lists), computed from VTK's vtk.module DEPENDS/PRIVATE_DEPENDS/
# IMPLEMENTATION_DEPENDS declarations. Every dependency must be listed
# explicitly: with the groups below disabled, VTK does NOT auto-enable
# dependencies of YES modules (it errors on disabled required modules).
# GUISupportQt and DICOM are added by the qt/dicom features.
set(VTK_MODULE_OPTIONS
    -DVTK_MODULE_ENABLE_VTK_ChartsCore=YES
    -DVTK_MODULE_ENABLE_VTK_CommonCache=YES
    -DVTK_MODULE_ENABLE_VTK_CommonColor=YES
    -DVTK_MODULE_ENABLE_VTK_CommonComputationalGeometry=YES
    -DVTK_MODULE_ENABLE_VTK_CommonCore=YES
    -DVTK_MODULE_ENABLE_VTK_CommonDataModel=YES
    -DVTK_MODULE_ENABLE_VTK_CommonExecutionModel=YES
    -DVTK_MODULE_ENABLE_VTK_CommonMath=YES
    -DVTK_MODULE_ENABLE_VTK_CommonMisc=YES
    -DVTK_MODULE_ENABLE_VTK_CommonSystem=YES
    -DVTK_MODULE_ENABLE_VTK_CommonTransforms=YES
    -DVTK_MODULE_ENABLE_VTK_DICOMParser=YES
    -DVTK_MODULE_ENABLE_VTK_diy2=YES
    -DVTK_MODULE_ENABLE_VTK_eigen=YES
    -DVTK_MODULE_ENABLE_VTK_expat=YES
    -DVTK_MODULE_ENABLE_VTK_exprtk=YES
    -DVTK_MODULE_ENABLE_VTK_fast_float=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersCellGrid=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersCore=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersExtraction=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersGeneral=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersGeometry=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersHybrid=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersHyperTree=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersModeling=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersReduction=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersSources=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersStatistics=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersTexture=YES
    -DVTK_MODULE_ENABLE_VTK_FiltersVerdict=YES
    -DVTK_MODULE_ENABLE_VTK_fmt=YES
    -DVTK_MODULE_ENABLE_VTK_freetype=YES
    -DVTK_MODULE_ENABLE_VTK_glad=YES
    -DVTK_MODULE_ENABLE_VTK_ImagingColor=YES
    -DVTK_MODULE_ENABLE_VTK_ImagingCore=YES
    -DVTK_MODULE_ENABLE_VTK_ImagingGeneral=YES
    -DVTK_MODULE_ENABLE_VTK_ImagingHybrid=YES
    -DVTK_MODULE_ENABLE_VTK_ImagingMath=YES
    -DVTK_MODULE_ENABLE_VTK_ImagingSources=YES
    -DVTK_MODULE_ENABLE_VTK_InfovisCore=YES
    -DVTK_MODULE_ENABLE_VTK_InteractionImage=YES
    -DVTK_MODULE_ENABLE_VTK_InteractionStyle=YES
    -DVTK_MODULE_ENABLE_VTK_InteractionWidgets=YES
    -DVTK_MODULE_ENABLE_VTK_IOCellGrid=YES
    -DVTK_MODULE_ENABLE_VTK_IOCore=YES
    -DVTK_MODULE_ENABLE_VTK_IOGeometry=YES
    -DVTK_MODULE_ENABLE_VTK_IOImage=YES
    -DVTK_MODULE_ENABLE_VTK_IOLegacy=YES
    -DVTK_MODULE_ENABLE_VTK_IOXML=YES
    -DVTK_MODULE_ENABLE_VTK_IOXMLParser=YES
    -DVTK_MODULE_ENABLE_VTK_jpeg=YES
    -DVTK_MODULE_ENABLE_VTK_jsoncpp=YES
    -DVTK_MODULE_ENABLE_VTK_kissfft=YES
    -DVTK_MODULE_ENABLE_VTK_kwiml=YES
    -DVTK_MODULE_ENABLE_VTK_lz4=YES
    -DVTK_MODULE_ENABLE_VTK_lzma=YES
    -DVTK_MODULE_ENABLE_VTK_metaio=YES
    -DVTK_MODULE_ENABLE_VTK_nlohmannjson=YES
    -DVTK_MODULE_ENABLE_VTK_octree=YES
    -DVTK_MODULE_ENABLE_VTK_ParallelCore=YES
    -DVTK_MODULE_ENABLE_VTK_ParallelDIY=YES
    -DVTK_MODULE_ENABLE_VTK_pegtl=YES
    -DVTK_MODULE_ENABLE_VTK_png=YES
    -DVTK_MODULE_ENABLE_VTK_pugixml=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingAnnotation=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingContext2D=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingContextOpenGL2=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingCore=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingFreeType=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingHyperTreeGrid=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingImage=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingLabel=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingOpenGL2=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingUI=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingVolume=YES
    -DVTK_MODULE_ENABLE_VTK_RenderingVolumeOpenGL2=YES
    -DVTK_MODULE_ENABLE_VTK_scn=YES
    -DVTK_MODULE_ENABLE_VTK_sqlite=YES
    -DVTK_MODULE_ENABLE_VTK_tiff=YES
    -DVTK_MODULE_ENABLE_VTK_token=YES
    -DVTK_MODULE_ENABLE_VTK_utf8=YES
    -DVTK_MODULE_ENABLE_VTK_verdict=YES
    -DVTK_MODULE_ENABLE_VTK_ViewsContext2D=YES
    -DVTK_MODULE_ENABLE_VTK_ViewsCore=YES
    -DVTK_MODULE_ENABLE_VTK_vtksys=YES
    -DVTK_MODULE_ENABLE_VTK_WrappingTools=YES
    -DVTK_MODULE_ENABLE_VTK_x11=YES
    -DVTK_MODULE_ENABLE_VTK_zlib=YES
)

set(FEATURE_OPTIONS)
if("qt" IN_LIST FEATURES)
    list(APPEND FEATURE_OPTIONS
        -DVTK_QT_VERSION=6
        -DVTK_MODULE_ENABLE_VTK_GUISupportQt=YES
    )
endif()
if("dicom" IN_LIST FEATURES)
    list(APPEND FEATURE_OPTIONS
        -DVTK_MODULE_ENABLE_VTK_DICOM=YES
        -DUSE_GDCM=ON
    )
endif()

# VTK's vtk_fetch_module() clones vtk-dicom into the shared source tree
# (Remote/DICOM); parallel debug/release configures race on that clone.
vcpkg_cmake_configure(
    SOURCE_PATH "${SOURCE_PATH}"
    DISABLE_PARALLEL_CONFIGURE
    OPTIONS
        ${VTK_MODULE_OPTIONS}
        ${FEATURE_OPTIONS}
        # Disable all module groups so VTK builds only the explicit closure
        # above, not its entire module set.
        -DVTK_GROUP_ENABLE_StandAlone=NO
        -DVTK_GROUP_ENABLE_Rendering=NO
        -DVTK_GROUP_ENABLE_Views=NO
        -DVTK_GROUP_ENABLE_Qt=NO
        -DVTK_GROUP_ENABLE_MPI=NO
        -DVTK_GROUP_ENABLE_Parallel=NO
        -DVTK_GROUP_ENABLE_Python=NO
        -DVTK_GROUP_ENABLE_Java=NO
        -DVTK_GROUP_ENABLE_Tcl=NO
        -DVTK_GROUP_ENABLE_Web=NO
        -DVTK_BUILD_TESTING=OFF
        -DVTK_BUILD_EXAMPLES=OFF
        -DVTK_WRAP_PYTHON=OFF
        -DVTK_WRAP_JAVA=OFF
        -DVTK_WRAP_TCL=OFF
        -DVTK_RELOCATABLE_INSTALL=ON
        -DVTK_VERSIONED_INSTALL=OFF
    MAYBE_UNUSED_VARIABLES
        USE_GDCM
        VTK_QT_VERSION
)

vcpkg_cmake_install()

if(EXISTS "${CURRENT_PACKAGES_DIR}/lib/cmake/vtk")
    vcpkg_cmake_config_fixup(PACKAGE_NAME vtk CONFIG_PATH lib/cmake/vtk)
else()
    file(GLOB VTK_CONFIG_SUBDIR RELATIVE "${CURRENT_PACKAGES_DIR}/lib/cmake"
        "${CURRENT_PACKAGES_DIR}/lib/cmake/vtk-*")
    vcpkg_cmake_config_fixup(PACKAGE_NAME vtk CONFIG_PATH "lib/cmake/${VTK_CONFIG_SUBDIR}")
endif()

vcpkg_copy_pdbs()

# VTK's installed CMake targets reference the utility executables under
# tools/vtk (release names and d-suffixed debug names side by side).
# Move them there; the DLLs stay in bin/.
file(GLOB VTK_RELEASE_TOOLS "${CURRENT_PACKAGES_DIR}/bin/*.exe")
file(GLOB VTK_DEBUG_TOOLS "${CURRENT_PACKAGES_DIR}/debug/bin/*.exe")
if(VTK_RELEASE_TOOLS OR VTK_DEBUG_TOOLS)
    file(INSTALL ${VTK_RELEASE_TOOLS} ${VTK_DEBUG_TOOLS}
        DESTINATION "${CURRENT_PACKAGES_DIR}/tools/vtk"
        USE_SOURCE_PERMISSIONS
    )
    file(REMOVE ${VTK_RELEASE_TOOLS} ${VTK_DEBUG_TOOLS})
endif()
file(REMOVE_RECURSE
    "${CURRENT_PACKAGES_DIR}/debug/include"
    "${CURRENT_PACKAGES_DIR}/debug/share"
)

file(INSTALL "${SOURCE_PATH}/Copyright.txt"
    DESTINATION "${CURRENT_PACKAGES_DIR}/share/${PORT}"
    RENAME copyright
)