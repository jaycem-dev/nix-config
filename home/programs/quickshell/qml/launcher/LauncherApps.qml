import Quickshell

ScriptModel {
    id: catalog

    property bool populated: false
    property string query: ""
    readonly property var iconPaths: new Map()
    readonly property var entries: populated ? DesktopEntries.applications.values
        .map(app => ({
            id: app.id,
            app: app,
            name: app.name,
            searchName: app.name.toLowerCase()
        }))
        .sort((a, b) => a.name.localeCompare(b.name)) : []

    objectProp: "id"
    values: {
        const query = catalog.query.trim().toLowerCase();
        return query ? catalog.entries.filter(entry => entry.searchName.includes(query)) : catalog.entries;
    }

    function iconSource(icon: string): string {
        if (!icon)
            return "";
        if (!iconPaths.has(icon)) {
            const path = Quickshell.iconPath(icon, true);
            if (path)
                iconPaths.set(icon, path);
        }
        return iconPaths.get(icon) ?? "";
    }
}
