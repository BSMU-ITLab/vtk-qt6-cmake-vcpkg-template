#include <QApplication>
#include <QCoreApplication>
#include <QMainWindow>
#include <QMdiArea>
#include <QMdiSubWindow>
#include <QSurfaceFormat>

#include <QVTKOpenGLNativeWidget.h>
#include <vtkAutoInit.h>
#include <vtkColorTransferFunction.h>
#include <vtkGenericOpenGLRenderWindow.h>
#include <vtkImageData.h>
#include <vtkNIFTIImageReader.h>
#include <vtkNew.h>
#include <vtkPiecewiseFunction.h>
#include <vtkRenderer.h>
#include <vtkSmartVolumeMapper.h>
#include <vtkVolume.h>
#include <vtkVolumeProperty.h>

// VTK 9+ requires explicit initialization of rendering module factories.
VTK_MODULE_INIT(vtkRenderingOpenGL2)
VTK_MODULE_INIT(vtkRenderingVolumeOpenGL2)
VTK_MODULE_INIT(vtkInteractionStyle)

int main(int argc, char* argv[])
{
    // Must precede QApplication: the widget reads the default surface format,
    // and MDI subwindows need shared OpenGL contexts.
    QSurfaceFormat::setDefaultFormat(QVTKOpenGLNativeWidget::defaultFormat());
    QApplication::setAttribute(Qt::AA_ShareOpenGLContexts);

    QApplication app(argc, argv);
    // Injected by CMake from APP_DISPLAY_NAME and project() VERSION - single source.
    QApplication::setApplicationName(QStringLiteral(APP_DISPLAY_NAME));
    QApplication::setApplicationVersion(QStringLiteral(APP_VERSION));

    QMainWindow mainWindow;
    mainWindow.setWindowTitle(QStringLiteral(APP_DISPLAY_NAME " " APP_VERSION));
    mainWindow.resize(1024, 768);

    auto* mdiArea = new QMdiArea(&mainWindow);
    mainWindow.setCentralWidget(mdiArea);

    // QVTKOpenGLNativeWidget requires a vtkGenericOpenGLRenderWindow.
    auto* vtkWidget = new QVTKOpenGLNativeWidget();
    vtkNew<vtkGenericOpenGLRenderWindow> renderWindow;
    vtkWidget->setRenderWindow(renderWindow);

    vtkNew<vtkRenderer> renderer;
    renderer->SetBackground(0.1, 0.12, 0.15);
    renderWindow->AddRenderer(renderer);

    vtkNew<vtkNIFTIImageReader> reader;
    const QString dataPath = QCoreApplication::applicationDirPath() + "/runtime-data/sample-volume.nii.gz";
    reader->SetFileName(dataPath.toUtf8().constData());
    reader->Update();

    vtkNew<vtkSmartVolumeMapper> volumeMapper;
    volumeMapper->SetInputConnection(reader->GetOutputPort());

    double range[2];
    reader->GetOutput()->GetScalarRange(range);

    vtkNew<vtkPiecewiseFunction> opacityFun;
    opacityFun->AddPoint(range[0], 0.0);
    opacityFun->AddPoint(range[0] + (range[1] - range[0]) * 0.25, 0.0);
    opacityFun->AddPoint(range[0] + (range[1] - range[0]) * 0.50, 0.2);
    opacityFun->AddPoint(range[1], 0.85);

    vtkNew<vtkColorTransferFunction> colorFun;
    colorFun->AddRGBPoint(range[0], 0.0, 0.0, 0.0);
    colorFun->AddRGBPoint(range[0] + (range[1] - range[0]) * 0.4, 0.7, 0.2, 0.2);
    colorFun->AddRGBPoint(range[0] + (range[1] - range[0]) * 0.7, 0.9, 0.7, 0.5);
    colorFun->AddRGBPoint(range[1], 1.0, 1.0, 1.0);

    vtkNew<vtkVolumeProperty> volumeProperty;
    volumeProperty->SetColor(colorFun);
    volumeProperty->SetScalarOpacity(opacityFun);
    volumeProperty->ShadeOn();
    volumeProperty->SetInterpolationTypeToLinear();

    vtkNew<vtkVolume> volume;
    volume->SetMapper(volumeMapper);
    volume->SetProperty(volumeProperty);

    renderer->AddVolume(volume);
    renderer->ResetCamera();

    QMdiSubWindow* subWindow = mdiArea->addSubWindow(vtkWidget);
    subWindow->setWindowTitle("3D NIfTI Volume");
    subWindow->resize(640, 480);
    subWindow->show();

    mainWindow.show();

    // Force the first frame once the window is exposed.
    renderWindow->Render();

    return app.exec();
}

