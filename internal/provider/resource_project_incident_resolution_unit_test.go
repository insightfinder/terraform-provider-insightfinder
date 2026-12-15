// Copyright (c) InsightFinder Inc.
// SPDX-License-Identifier: MPL-2.0

package provider

import (
	"encoding/json"
	"reflect"
	"testing"

	"github.com/hashicorp/terraform-plugin-framework/attr"
	"github.com/hashicorp/terraform-plugin-framework/types"
)

func incidentResolutionTestObject() types.Object {
	return types.ObjectValueMust(incidentResolutionSettingAttrTypes, map[string]attr.Value{
		"enabled":              types.BoolValue(true),
		"core_id_path":         types.StringValue("alert->core->id"),
		"core_status_path":     types.StringValue("alert->core->status"),
		"active_status":        types.StringValue("active"),
		"resolved_status":      types.StringValue("resolved"),
		"lookback_window_mins": types.Int64Value(240),
	})
}

func TestIncidentResolutionSettingToAPI(t *testing.T) {
	got := incidentResolutionSettingToAPI(incidentResolutionTestObject())
	want := map[string]interface{}{
		"enabled":            true,
		"coreIdPath":         "alert->core->id",
		"coreStatusPath":     "alert->core->status",
		"activeStatus":       "active",
		"resolvedStatus":     "resolved",
		"lookbackWindowMins": 240,
	}
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("incidentResolutionSettingToAPI() = %#v, want %#v", got, want)
	}
}

func TestIncidentResolutionSettingFromAPI(t *testing.T) {
	// Shape returned by the watch-tower-setting GET API (numbers decode as float64).
	var settings map[string]interface{}
	raw := `{"incidentResolutionSetting":{"enabled":true,"coreIdPath":"alert->core->id","coreStatusPath":"alert->core->status","activeStatus":"active","resolvedStatus":"resolved","lookbackWindowMins":240}}`
	if err := json.Unmarshal([]byte(raw), &settings); err != nil {
		t.Fatal(err)
	}

	got := incidentResolutionSettingFromAPI(settings)
	if !got.Equal(incidentResolutionTestObject()) {
		t.Fatalf("incidentResolutionSettingFromAPI() = %s, want %s", got, incidentResolutionTestObject())
	}
}

func TestIncidentResolutionSettingFromAPIAbsent(t *testing.T) {
	got := incidentResolutionSettingFromAPI(map[string]interface{}{})
	if !got.IsNull() {
		t.Fatalf("expected null object when setting is absent, got %s", got)
	}
}

func TestPopulateSettingsIncidentResolution(t *testing.T) {
	plan := projectResourceModel{IncidentResolutionSetting: incidentResolutionTestObject()}
	if _, ok := populateSettings(&plan)["incidentResolutionSetting"]; !ok {
		t.Fatal("expected incidentResolutionSetting in settings payload")
	}

	plan.IncidentResolutionSetting = types.ObjectNull(incidentResolutionSettingAttrTypes)
	if _, ok := populateSettings(&plan)["incidentResolutionSetting"]; ok {
		t.Fatal("incidentResolutionSetting must not be sent when not configured")
	}
}
