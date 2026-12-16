class DashboardsController < ApplicationController
  PROMPT = "Chart open issues by component, including those with no component. " \
           "Add a choice button labeled 'Show open checkout issues'."

  def show
    @open_count = Issue.where(status: "open").count
  end
end
