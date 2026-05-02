import com.android.build.gradle.AppExtension

val android = project.extensions.getByType(AppExtension::class.java)

android.apply {
    flavorDimensions("flavor-type")

    productFlavors {
        create("develop") {
            dimension = "flavor-type"
            applicationId = "com.youssefguba.todo_app.dev"
            resValue(type = "string", name = "app_name", value = "Todo Dev App")
        }
        create("production") {
            dimension = "flavor-type"
            applicationId = "com.youssefguba.todo_app"
            resValue(type = "string", name = "app_name", value = "Todo App")
        }
    }
}