allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// camera_android_camerax 0.6.30 (pulled in by flutter_ai_toolkit →
// flutter_picture_taker → camera 0.11.x) compiles against CameraX 1.5.3, whose
// camera-core API jar carries JSpecify type annotations on a field of type
// androidx.concurrent.futures.CallbackToFutureAdapter. camera-core declares
// concurrent-futures as `implementation`, so it is on the plugin's runtime
// classpath but NOT its compile classpath, and newer javac (JDK 21+, here 25)
// fails with "class file for ...CallbackToFutureAdapter not found".
// Upstream fixed this the same way in camera_android_camerax 0.7.4+6, but camera
// 0.11.x pins camerax ^0.6.x. compileOnly + the version already resolved at
// runtime (1.1.0) adds it for compilation only: the APK contents are unchanged.
// Remove once camera_android_camerax >= 0.7.4+6 is used.
subprojects {
    if (name == "camera_android_camerax") {
        plugins.withId("com.android.library") {
            dependencies.add(
                "compileOnly",
                "androidx.concurrent:concurrent-futures:1.1.0",
            )
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
