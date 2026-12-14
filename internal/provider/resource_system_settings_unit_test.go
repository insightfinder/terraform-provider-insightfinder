// Copyright (c) InsightFinder Inc.
// SPDX-License-Identifier: MPL-2.0

package provider

import (
	"context"
	"testing"

	"github.com/hashicorp/terraform-plugin-framework/types"

	"github.com/insightfinder/terraform-provider-insightfinder/internal/provider/client"
)

// TestEmailConfigPerProject_RoundTrip checks that email_config_per_project converts to a valid
// Terraform map (element type matches emailConfigPerProjectModel) and back without losing values.
func TestEmailConfigPerProject_RoundTrip(t *testing.T) {
	ctx := context.Background()
	in := map[string]client.EmailConfigPerProject{
		"p1": {SendMetricDescriptionForLogToMetricIncident: true},
		"p2": {SendMetricDescriptionForLogToMetricIncident: false},
	}

	tfMap, diags := emailConfigPerProjectToTF(ctx, in)
	if diags.HasError() {
		t.Fatalf("emailConfigPerProjectToTF returned errors: %v", diags.Errors())
	}

	out, diags := emailConfigPerProjectFromTF(ctx, tfMap)
	if diags.HasError() {
		t.Fatalf("emailConfigPerProjectFromTF returned errors: %v", diags.Errors())
	}
	if len(out) != len(in) {
		t.Fatalf("got %d entries, want %d", len(out), len(in))
	}
	for k, v := range in {
		if out[k] != v {
			t.Errorf("entry %q = %+v, want %+v", k, out[k], v)
		}
	}
}

// TestEmailConfigPerProject_EmptyAndUnmanaged checks that a nil API map reads as an empty
// (not null) map, and that a null or unknown Terraform map is sent as nil so the client keeps
// the fetched value.
func TestEmailConfigPerProject_EmptyAndUnmanaged(t *testing.T) {
	ctx := context.Background()

	tfMap, diags := emailConfigPerProjectToTF(ctx, nil)
	if diags.HasError() {
		t.Fatalf("emailConfigPerProjectToTF returned errors: %v", diags.Errors())
	}
	if tfMap.IsNull() || len(tfMap.Elements()) != 0 {
		t.Errorf("nil API map should read as an empty map, got %v", tfMap)
	}

	for _, m := range []types.Map{
		types.MapNull(emailConfigPerProjectObjectType()),
		types.MapUnknown(emailConfigPerProjectObjectType()),
	} {
		out, diags := emailConfigPerProjectFromTF(ctx, m)
		if diags.HasError() {
			t.Fatalf("emailConfigPerProjectFromTF returned errors: %v", diags.Errors())
		}
		if out != nil {
			t.Errorf("null/unknown map should convert to nil, got %v", out)
		}
	}
}
