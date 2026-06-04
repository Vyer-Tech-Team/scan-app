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

// AGP 8+ requires every Android module to declare a namespace.
// Some older Flutter plugins (e.g. edge_detection 1.1.3) only declare it
// via the manifest's package attribute. Inject the namespace from the
// manifest package when missing.
subprojects {
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.gradle.LibraryExtension>("android") {
            if (namespace.isNullOrEmpty()) {
                val manifestFile = file("src/main/AndroidManifest.xml")
                if (manifestFile.exists()) {
                    val manifestText = manifestFile.readText()
                    val match = Regex("""package="([^"]+)"""").find(manifestText)
                    if (match != null) {
                        namespace = match.groupValues[1]
                    }
                }
            }
        }
    }
}

// edge_detection 1.1.3 still pins Java 1.8 in its own gradle file, but the
// modern Kotlin toolchain in this project compiles to JVM 21 by default,
// which AGP 8 rejects. Force matching JVM targets for that one module only.
subprojects {
    if (name == "edge_detection") {
        plugins.withId("com.android.library") {
            extensions.configure<com.android.build.gradle.LibraryExtension>("android") {
                compileOptions {
                    sourceCompatibility = JavaVersion.VERSION_1_8
                    targetCompatibility = JavaVersion.VERSION_1_8
                }
            }
        }
        tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
            kotlinOptions {
                jvmTarget = "1.8"
            }
        }
    }
}

// Multiple transitive deps pull in androidx.annotation:annotation-experimental
// at slightly different versions. Gradle resolves to 1.4.1, but the dex merger
// has been seeing R-class collisions from stale 1.4.0 transforms in the cache.
// Force every configuration to a single version so only one R is generated.
subprojects {
    configurations.all {
        resolutionStrategy {
            force("androidx.annotation:annotation-experimental:1.4.1")
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
