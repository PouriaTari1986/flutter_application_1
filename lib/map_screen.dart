import 'package:flutter/material.dart';
import 'package:flutter_application_1/gen/assets.gen.dart';
import 'package:flutter_application_1/styles/back_button.dart';
import 'package:flutter_application_1/styles/dimens.dart';
import 'package:flutter_application_1/styles/text_styles.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geocoding/geocoding.dart';

class CurrentWidgetState {
  CurrentWidgetState._();

  static const stateSelectOrigin = 0;
  static const stateSelectDestination = 1;
  static const stateRequestDriver = 2;
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String distance = "در حال محاسبه فاصله";
  String destinationAddress = "آدرس مقصد";
  String originAddress = "آدرس مبدا";
  List<GeoPoint> geoPoint = [];
  List currentWidgetList = [CurrentWidgetState.stateSelectOrigin];
  Widget markerIcon = SvgPicture.asset(
    Assets.icons.origin,
    height: 100,
    width: 40,
  );

  Widget originIcon = SvgPicture.asset(
    Assets.icons.origin,
    height: 100,
    width: 40,
  );

  Widget destinationIcon = SvgPicture.asset(
    Assets.icons.destination,
    height: 100,
    width: 40,
  );

  MapController mapController = MapController(
    initMapWithUserPosition: UserTrackingOption(enableTracking: true),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: [
            //osm Map
            SizedBox.expand(
              child: OSMFlutter(
                controller: mapController,

                mapIsLoading: SpinKitCircle(color: Colors.black),
                osmOption: OSMOption(
                  userTrackingOption: UserTrackingOption(enableTracking: true),
                  isPicker: true,
                  zoomOption: ZoomOption(
                    initZoom: 15,
                    minZoomLevel: 8,
                    maxZoomLevel: 18,
                    stepZoom: 1,
                  ),
                  userLocationMarker: UserLocationMaker(
                    personMarker: MarkerIcon(iconWidget: originIcon),
                    directionArrowMarker: MarkerIcon(iconWidget: originIcon),
                  ),
                ),
              ),
            ),

            //current Widget
            currentWidget(),
            MyBackButton(
              onPressed: () {
               
               switch (currentWidgetList.last) {
                 case CurrentWidgetState.stateSelectOrigin:
                   
                   break;
                 case CurrentWidgetState.stateSelectDestination:
                   geoPoint.removeLast();
                   markerIcon =originIcon;
                   break;
                 case CurrentWidgetState.stateRequestDriver:
                   mapController.advancedPositionPicker();
                   mapController.removeMarker(geoPoint.last);
                   geoPoint.removeLast();
                   markerIcon = destinationIcon;
                   break;
                 default:
               }
                setState(() {
                  currentWidgetList.removeLast();
                });

              },
            ),
          ],
        ),
      ),
    );
  }

  Widget currentWidget() {
    Widget widget = origin();

    switch (currentWidgetList.last) {
      case CurrentWidgetState.stateSelectOrigin:
        widget = origin();
        break;

      case CurrentWidgetState.stateSelectDestination:
        widget = destination();
        break;

      case CurrentWidgetState.stateRequestDriver:
        widget = requestDriver();
        break;
    }
    return widget;
  }

  Widget origin() {
    return Positioned(
      bottom: Dimens.medium,
      left: 0,
      right: 0,
      child: Padding(
        padding: EdgeInsets.all(Dimens.large),
        child: ElevatedButton(
          onPressed: (() async {
            GeoPoint originPoint = await mapController
                .getCurrentPositinAdvancedPositionPicker();
            geoPoint.add(originPoint);

            markerIcon = destinationIcon;
            await mapController.addMarker(
              originPoint,
              markerIcon: MarkerIcon(iconWidget: destinationIcon),
            );

            setState(() {
              currentWidgetList.add(CurrentWidgetState.stateSelectDestination);
            });
            mapController.init();
          }),

          child: Text("انتخاب مبدا", style: MyTextStyles.bottum),
        ),
      ),
    );
  }

  Widget destination() {
    return Positioned(
      bottom: Dimens.medium,
      left: 0,
      right: 0,
      child: Padding(
        padding: EdgeInsets.all(Dimens.large),
        child: ElevatedButton(
          onPressed: (() async {
            await mapController.getCurrentPositinAdvancedPositionPicker().then((
              value,
            ) {
              geoPoint.add(value);
            });
            mapController.cancleAdvancedPositionPicker();
            await mapController.addMarker(
              geoPoint.first,
              markerIcon: MarkerIcon(iconWidget: originIcon),
            );
            await mapController.addMarker(
              geoPoint.last,
              markerIcon: MarkerIcon(iconWidget: destinationIcon),
            );

            setState(() {
              currentWidgetList.add(CurrentWidgetState.stateRequestDriver);
            });
            await distance2point(geoPoint.first, geoPoint.last).then((onValue) {
              setState(() {
                if (onValue <= 1000) {
                  distance = 'فالصله تا مقصد ${onValue.toInt()} متر';
                } else {
                  distance = 'فالصله تا مقصد ${onValue ~/ 1000} کیلومتر';
                }
              });
            });
             getAddress();
          }),
         

          child: Text("انتخاب مقصد", style: MyTextStyles.bottum),
        ),
      ),
    );
  }

  Widget requestDriver() {
    mapController.zoomOut();
    return Positioned(
      bottom: Dimens.medium,
      left: 0,
      right: 0,
      child: Padding(
        padding: EdgeInsets.all(Dimens.large),
        child: Column(
          children: [
            Container(
              height: 58,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimens.medium),
                color: Colors.white,
              ),
              child: Center(child: Text("مبدا:$originAddress")),
            ),
            SizedBox(height: Dimens.small),
            Container(
              height: 58,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Dimens.medium),
                color: Colors.white,
              ),
              child: Center(child: Text("مقصد:$destinationAddress")),
            ),
            SizedBox(height: Dimens.small),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},

                child: Text(" درخواست راننده", style: MyTextStyles.bottum),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> getAddress() async {
    try {
      await placemarkFromCoordinates(
        geoPoint.last.latitude,
        geoPoint.last.longitude,
        localIdentifier: "fa",
      ).then((List<Placemark> plist) {
        setState(() {
          destinationAddress =
              "${plist.first.locality}${plist.first.thoroughfare}${plist[2].name}";
        });
      });
    } catch (e) {
      destinationAddress = "مقصد یافت نشد";
    }
    try {
      await placemarkFromCoordinates(
        geoPoint.first.latitude,
        geoPoint.first.longitude,
        localIdentifier: "fa",
      ).then((List<Placemark> plist) {
        setState(() {
          originAddress =
              "${plist.first.locality}${plist.first.thoroughfare}${plist[2].name}";
        });
      });
    } catch (e) {
      originAddress = "آدرست یافت نشد";
    }
  }
}
