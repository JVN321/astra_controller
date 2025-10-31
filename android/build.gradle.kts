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
    // Fix for flutter_bluetooth_serial namespace issue
    if (project.name == "flutter_bluetooth_serial") {
        project.apply {
            afterEvaluate {
                extensions.findByType(com.android.build.gradle.LibraryExtension::class.java)?.apply {
                    namespace = "io.github.edufolly.flutterbluetoothserial"
                }
            }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
