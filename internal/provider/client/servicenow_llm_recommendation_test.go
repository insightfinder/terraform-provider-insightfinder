// Copyright (c) InsightFinder Inc.
// SPDX-License-Identifier: MPL-2.0

package client

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestGetServiceNowConfig_LLMRecommendationField(t *testing.T) {
	tests := []struct {
		name    string
		root    interface{}
		configs map[string]interface{}
		want    string
	}{
		{
			name:    "root level",
			root:    "u_probable_cause",
			configs: map[string]interface{}{"systemIds": []string{}},
			want:    "u_probable_cause",
		},
		{
			name:    "falls back to configs",
			configs: map[string]interface{}{"systemIds": []string{}, "serviceNowLLMRecommendationField": "u_llm_field"},
			want:    "u_llm_field",
		},
		{
			name:    "absent",
			configs: map[string]interface{}{"systemIds": []string{}},
			want:    "",
		},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			configs, _ := json.Marshal(tt.configs)
			entry := map[string]interface{}{
				"account":      "admin",
				"service_host": "https://sn.example.com",
				"configs":      string(configs),
			}
			if tt.root != nil {
				entry["serviceNowLLMRecommendationField"] = tt.root
			}
			server := serviceNowListServer(entry)
			defer server.Close()

			c, _ := NewClient(server.URL, "test_user", "test_key")
			got, err := c.GetServiceNowConfig("admin", "https://sn.example.com", "test_user")
			if err != nil || got == nil {
				t.Fatalf("got %v, err %v", got, err)
			}
			if got.ServiceNowLLMRecField != tt.want {
				t.Errorf("ServiceNowLLMRecField = %q, want %q", got.ServiceNowLLMRecField, tt.want)
			}
		})
	}
}

func TestCreateOrUpdateServiceNowConfig_LLMRecommendationFieldForm(t *testing.T) {
	tests := []struct {
		name   string
		verify bool
		field  string
		want   string
		absent bool
	}{
		{name: "set", field: "u_probable_cause", want: "u_probable_cause"},
		{name: "unset is not sent", absent: true},
		{name: "verify call omits it", verify: true, field: "u_probable_cause", absent: true},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
				if err := r.ParseForm(); err != nil {
					t.Fatalf("Failed to parse form: %v", err)
				}
				got, ok := r.PostForm["serviceNowLLMRecommendationField"]
				if tt.absent && ok {
					t.Errorf("serviceNowLLMRecommendationField present (%v), want absent", got)
				}
				if !tt.absent && (!ok || got[0] != tt.want) {
					t.Errorf("serviceNowLLMRecommendationField = %v, want %q", got, tt.want)
				}
				_, _ = w.Write([]byte(`{"success":true}`))
			}))
			defer server.Close()

			c, _ := NewClient(server.URL, "test_user", "test_key")
			cfg := ServiceNowConfig{Account: "a", ServiceHost: "h", ServiceNowLLMRecField: tt.field}
			if err := c.CreateOrUpdateServiceNowConfig(&cfg, "test_user", tt.verify); err != nil {
				t.Fatalf("Unexpected error: %v", err)
			}
		})
	}
}
