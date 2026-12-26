import SwiftUI
import MapKit

struct WorldMapView: View, Equatable {
    let reference: GeoReference
    let points: [Vector]
    var target: Vector?
    var live = false
    @State private var fitToken = 0

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.reference == rhs.reference && lhs.target == rhs.target &&
            lhs.live == rhs.live && lhs.points == rhs.points
    }

    private func coordinate(_ point: Vector) -> CLLocationCoordinate2D? {
        guard let value = reference.coordinate(point) else { return nil }
        let result = CLLocationCoordinate2D(latitude:value.latitude,longitude:value.longitude)
        return CLLocationCoordinate2DIsValid(result) ? result : nil
    }

    var body: some View {
        let route = points.compactMap(coordinate)
        if let start = route.first, let end = route.last {
            VStack(spacing:8) {
                HStack(spacing:10) {
                    Label("GNSS ±\(reference.accuracy, specifier:"%.0f") m",systemImage:"scope")
                    Text(L(reference.aligned ? "方向已校准" : "方向估算中"))
                        .foregroundStyle(reference.aligned ? Color.rayAccent : Color.rayWarm)
                    Spacer(minLength:0)
                    Button {
                        fitToken += 1
                    } label: {
                        Image(systemName:"viewfinder").frame(width:24,height:24)
                    }.buttonStyle(.bordered).accessibilityLabel("显示整条轨迹")
                }.font(.caption.weight(.medium)).lineLimit(1).minimumScaleFactor(0.75)
                CompatMapView(route:route,start:start,end:end,
                              goal:target.flatMap(coordinate),live:live,fitToken:fitToken)
                    .clipShape(RoundedRectangle(cornerRadius:20))
            }
        } else {
            ContentUnavailableView("等待有效轨迹",systemImage:"map")
        }
    }
}

private struct CompatMapView: UIViewRepresentable {
    let route: [CLLocationCoordinate2D]
    let start: CLLocationCoordinate2D
    let end: CLLocationCoordinate2D
    let goal: CLLocationCoordinate2D?
    let live: Bool
    let fitToken: Int

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.delegate = context.coordinator
        map.pointOfInterestFilter = .excludingAll
        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        map.removeOverlays(map.overlays)
        map.removeAnnotations(map.annotations)
        if route.count > 1 {
            let line = MKPolyline(coordinates:route,count:route.count)
            map.addOverlay(line)
            let a = MKPointAnnotation()
            a.coordinate = start
            a.title = "起点"
            map.addAnnotation(a)
        }
        let b = MKPointAnnotation()
        b.coordinate = end
        b.title = L(live ? "当前位置" : "终点")
        map.addAnnotation(b)
        if let goal {
            let c = MKPointAnnotation()
            c.coordinate = goal
            c.title = "回溯目标"
            map.addAnnotation(c)
        }
        if context.coordinator.lastToken != fitToken || !context.coordinator.didFit {
            context.coordinator.lastToken = fitToken
            context.coordinator.didFit = true
            map.showAnnotations(map.annotations,animated:false)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator: NSObject, MKMapViewDelegate {
        var lastToken = -1
        var didFit = false

        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline:polyline)
                renderer.strokeColor = UIColor(Color.rayAccent)
                renderer.lineWidth = 4
                return renderer
            }
            return MKOverlayRenderer(overlay:overlay)
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard !(annotation is MKUserLocation) else { return nil }
            let id = "ray-pin"
            let view = mapView.dequeueReusableAnnotationView(withIdentifier:id) ?? MKMarkerAnnotationView(annotation:annotation,reuseIdentifier:id)
            view.annotation = annotation
            if let marker = view as? MKMarkerAnnotationView {
                marker.markerTintColor = annotation.title == "起点" ? UIColor(Color.raySelection)
                    : annotation.title == "回溯目标" ? UIColor(Color.rayWarm) : UIColor(Color.rayAction)
            }
            return view
        }
    }
}
